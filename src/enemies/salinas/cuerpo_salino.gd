extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas de las Salinas del Llanto (Reino Sumergido): lo que quedó en el fondo de las eras cuando el agua
## del tributo se secó. Loza, cal, coral y plata de rezo, con la lágrima todavía adentro.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"cal": ["marmol_aguja", "f3f2dc", 0.79, 2.5, 1.0, 0.0], "cal_vieja": ["revoque", "cfc6ae", 0.92, 2.2, 1.0, 0.0],
	"sal": ["arena_cristal", "f6f1ea", 0.55, 2.6, 1.0, 0.0], "costra": ["piedra_partida", "d6cfc4", 0.9, 2.2, 1.0, 0.0],
	"cristal_sal": ["cristal", "d2eef4", 0.08, 1.6, 0.7, 0.0], "loza": ["marmol_aguja", "f5f4ee", 0.14, 1.4, 1.0, 0.0],
	"azul": ["marmol_aguja", "1a4fb4", 0.16, 1.6, 1.0, 0.0], "azul_claro": ["marmol_aguja", "7fb0dc", 0.18, 1.6, 1.0, 0.0],
	"arcilla": ["revoque", "b44530", 0.77, 2.0, 1.0, 0.0], "barro": ["barro", "8a5236", 0.9, 2.0, 1.0, 0.0],
	"nacar": ["colmillo", "f7c3bd", 0.2, 3.0, 1.0, 0.28], "nacar_azul": ["colmillo", "b4d8e2", 0.18, 3.0, 1.0, 0.3],
	"marfil": ["colmillo", "efe4c6", 0.35, 3.0, 1.0, 0.0], "hueso": ["hueso", "e4dcc8", 0.6, 2.6, 1.0, 0.0],
	"plata": ["hierro", "c5dae8", 0.24, 2.1, 1.0, 0.85], "plata_vieja": ["hierro", "76838c", 0.5, 2.6, 1.0, 0.75],
	"hojalata": ["hierro", "a9b2b4", 0.38, 2.4, 1.0, 0.9], "oro": ["bronce", "e0b850", 0.24, 2.0, 1.0, 0.95],
	"bronce": ["bronce", "a87c40", 0.38, 1.8, 1.0, 0.9], "verdin": ["bronce", "4f9a82", 0.7, 2.2, 1.0, 0.4],
	"coral": ["piedra_partida", "ea6860", 0.63, 3.0, 1.0, 0.0], "coral_viejo": ["piedra_partida", "a8464a", 0.8, 2.6, 1.0, 0.0],
	"musgo": ["piel_bicho", "1f7059", 0.56, 2.0, 1.0, 0.0], "piel_azul": ["piel_bicho", "2f6cc4", 0.32, 2.6, 1.0, 0.0],
	"panza": ["piel_bicho", "e8dcc8", 0.45, 2.8, 1.0, 0.0], "piel_pez": ["piel_bicho", "5c9cae", 0.25, 2.8, 1.0, 0.15],
	"piel_oscura": ["piel_bicho", "1d3340", 0.3, 2.4, 1.0, 0.0], "carne": ["piel_bicho", "e0887a", 0.35, 2.6, 1.0, 0.0],
	"quitina": ["piel_bicho", "24486c", 0.25, 2.6, 1.0, 0.2], "quitina_roja": ["piel_bicho", "b0482e", 0.28, 2.6, 1.0, 0.0],
	"aleta": ["membrana", "74c4d4", 0.35, 2.0, 0.72, 0.0], "agua": ["cristal", "62d2ea", 0.05, 1.6, 0.55, 0.0],
	"vidrio": ["cristal", "4f9c84", 0.06, 1.6, 0.5, 0.0], "esponja": ["corteza", "d89a3e", 0.95, 2.8, 1.0, 0.0],
	"esponja_honda": ["corteza", "7c3a22", 0.95, 3.0, 1.0, 0.0], "madera": ["madera_viga", "6e5a46", 0.88, 2.0, 1.0, 0.0],
	"tabla": ["madera_tabla", "aaa08e", 0.85, 2.0, 1.0, 0.0], "soga": ["paja", "bca26c", 0.92, 4.0, 1.0, 0.0],
	"mimbre": ["paja", "9a7442", 0.9, 3.4, 1.0, 0.0], "lacre": ["marmol_aguja", "c01f2c", 0.12, 1.8, 1.0, 0.0],
	"hilo": ["tela", "c22a34", 0.9, 4.0, 1.0, 0.0], "lienzo": ["tela", "ece4d2", 0.92, 2.6, 1.0, 0.0],
	"luto": ["tela", "1c1f2c", 0.95, 2.4, 1.0, 0.0], "velo": ["tela", "dff2f4", 0.9, 2.0, 0.5, 0.0],
	"lana": ["pelaje", "3f7f86", 0.95, 3.0, 1.0, 0.0], "cuero": ["cuero", "6a4432", 0.65, 2.6, 1.0, 0.0],
	"parpado": ["cuero", "c49a8c", 0.55, 2.8, 1.0, 0.0], "pupila": ["obsidiana", "0d0e16", 0.08, 2.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"lagrima": ["8cf0ff", 2.4], "agua_viva": ["30e5fe", 3.0], "sol": ["ffaf3a", 3.0], "ojo": ["fff0b8", 3.6],
	"ojo_rojo": ["ff4a40", 3.4], "fiebre": ["ff7a30", 2.8], "perla": ["ffe8f2", 1.2], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"manta_de_cal", &"pez_exvoto", &"pez_lagrima"]
const RASTREROS: Array[StringName] = [&"bogavante_reloj", &"ermitanio_dedal", &"ostra_huerfana", &"pepino_marfil",
	&"rastrillo_ciego", &"salamanquesa_azul", &"basilica_coral"]

static var _saladero: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _saladero.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_saladero[especie] = l
	return _saladero[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "salinas_")

func _andares() -> Dictionary:
	return _pasear(especie)

## Los gestos están escritos en segundos reales, con el golpe donde vence el aviso. Pero el enemigo estira cada animación según su
## `windup`, así que acá se compensa: sin esto, los avisos cortos pegarían con el cuerpo antes de tiempo.
func _golpes() -> Dictionary:
	var gestos := _atacar(especie)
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

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"alfiler_rojo": _alfiler(l)
		&"basilica_coral": _basilica(l)
		&"bogavante_reloj": _bogavante(l)
		&"cantaro_mudo": _cantaro(l)
		&"caracola_tono": _caracola(l)
		&"ermitanio_dedal": _ermitanio(l)
		&"esponja_fiebre": _esponja(l)
		&"estrella_manca": _estrella(l)
		&"garrafa_perlas": _garrafa(l)
		&"madre_salmuera": _madre(l)
		&"manta_de_cal": _manta(l)
		&"noria_sedienta": _noria(l)
		&"ostra_huerfana": _ostra(l)
		&"pepino_marfil": _pepino(l)
		&"pez_exvoto": _exvoto(l)
		&"pez_lagrima": _lagrima(l)
		&"rastrillo_ciego": _rastrillo(l)
		&"recaudador_lagrimas": _recaudador(l)
		&"salamanquesa_azul": _salamanquesa(l)
		&"sifon_vivo": _sifon(l)


## Corona de élite: un aro de luz que solo se prende en las criaturas élite.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Alfiler de cabeza de vidrio que se puso a bordar: el carrete por cintura, el bastidor en una mano y en la otra la espina.
static func _alfiler(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.96, 0), NULO, "esfera", [0.1, 0.18], "plata")
	_tramo(l, "muslo_*", "cadera", Vector3(0.08, -0.02, 0), Vector3(0, 0, 4), 0.47, 0.04, 0.028, "plata")
	_q(l, "rodilla_*", "muslo_*", Vector3(0, -0.47, 0), NULO, "esfera", [0.045], "plata_vieja")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.47, 0), Vector3(0, 0, -4), 0.47, 0.03, 0.006, "plata")
	_q(l, "torso", "cadera", Vector3(0, 0.05, 0), Vector3(-4, 0, 0), "cono", [0.05, 0.035, 0.78, 8], "plata", Vector3(0, 0.39, 0))
	_q(l, "carrete", "torso", Vector3(0, 0.2, 0), NULO, "cono", [0.15, 0.15, 0.24, 14], "hilo")
	for k in 2:
		_q(l, "tapa_%d" % k, "carrete", Vector3(0, -0.14 + 0.28 * k, 0), NULO, "cono", [0.2, 0.2, 0.04, 14], "tabla")
	for k in 3:
		_q(l, "vuelta_%d" % k, "carrete", Vector3(0, -0.07 + 0.07 * k, 0), Vector3(5, 0, 4), "toro", [0.13, 0.17], "hilo")
	_q(l, "cabeza", "torso", Vector3(0, 0.88, 0), NULO, "esfera", [0.2], "lacre")
	_q(l, "engaste", "cabeza", Vector3(0, -0.17, 0), NULO, "cono", [0.05, 0.11, 0.1, 10], "plata")
	_q(l, "ojo_*", "cabeza", Vector3(0.075, 0.03, -0.17), NULO, "esfera", [0.034], "ojo")
	_q(l, "hombro_*", "torso", Vector3(0.1, 0.66, 0), NULO, "capsula", [0.035, 0.2], "plata_vieja", NULO, Vector3(0, 0, 90))
	_tramo(l, "brazo_*", "hombro_*", Vector3(0.1, 0, 0), Vector3(18, 0, 14), 0.36, 0.034, 0.024, "plata")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(58, 0, -8), 0.34, 0.026, 0.02, "plata")
	_q(l, "espina", "antebrazo_d", Vector3(0, -0.34, 0), Vector3(-70, 0, 0), "cono", [0.03, 0.003, 1.15, 7], "hueso", Vector3(0, 0.3, 0))
	for k in 5: # las costillas que le quedaron al pez
		_q(l, "costilla_%d" % k, "espina", Vector3(0, -0.1 + 0.13 * k, 0), Vector3(0, 0, 0), "prisma", [0.3 - 0.045 * k, 0.07, 0.02], "hueso")
	_q(l, "ojal", "espina", Vector3(0, -0.3, 0), NULO, "toro", [0.025, 0.05], "hueso", NULO, Vector3(90, 0, 0))
	_q(l, "hebra_0", "ojal", Vector3(0, -0.04, 0), Vector3(40, 0, 0), "cono", [0.008, 0.01, 0.34, 5], "hilo", Vector3(0, -0.17, 0))
	_q(l, "hebra_1", "hebra_0", Vector3(0, -0.34, 0), Vector3(20, 0, 10), "cono", [0.004, 0.008, 0.3, 5], "hilo", Vector3(0, -0.15, 0))
	_q(l, "bastidor", "antebrazo_i", Vector3(0, -0.5, 0), Vector3(-10, 0, 0), "toro", [0.16, 0.19], "tabla", NULO, Vector3(90, 0, 0))
	_q(l, "pano", "bastidor", NULO, NULO, "cono", [0.165, 0.165, 0.012, 16], "lienzo", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "puntada_%d" % k, "bastidor", Vector3(-0.07 + 0.07 * k, 0.03 * (k % 2), -0.008), Vector3(0, 0, 40), "caja", [0.05, 0.014, 0.012], "hilo")
	_aro(l, "cabeza", Vector3(0, 0.26, 0), 0.13)


## La basílica que salió del arrecife: nave de coral, dos torres, arbotantes por patas y el badajo colgando en la puerta.
static func _basilica(l: Array) -> void:
	_q(l, "nave", "raiz", Vector3(0, 1.0, 0), NULO, "caja", [1.0, 0.74, 1.5], "coral", Vector3(0, 0.37, 0))
	_q(l, "zocalo", "nave", Vector3(0, 0.02, 0), NULO, "caja", [1.14, 0.12, 1.62], "coral_viejo")
	_q(l, "techo", "nave", Vector3(0, 0.74, 0.05), NULO, "prisma", [1.14, 0.46, 1.44], "cal_vieja", Vector3(0, 0.23, 0))
	_q(l, "frente", "nave", Vector3(0, 0, -0.78), NULO, "caja", [1.1, 0.96, 0.14], "cal", Vector3(0, 0.48, 0))
	_q(l, "hastial", "frente", Vector3(0, 0.95, 0), NULO, "prisma", [1.0, 0.44, 0.14], "cal", Vector3(0, 0.22, 0))
	_q(l, "puerta", "frente", Vector3(0, 0.22, -0.05), NULO, "caja", [0.44, 0.44, 0.08], "pupila")
	_q(l, "arco", "puerta", Vector3(0, 0.22, 0), NULO, "cono", [0.22, 0.22, 0.08, 16], "pupila", NULO, Vector3(90, 0, 0))
	_q(l, "roseton", "frente", Vector3(0, 0.82, -0.08), NULO, "toro", [0.13, 0.19], "coral", NULO, Vector3(90, 0, 0))
	_q(l, "ojo", "roseton", NULO, NULO, "esfera", [0.13], "agua_viva", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "badajo", "puerta", Vector3(0, 0.36, -0.08), NULO, "cono", [0.02, 0.02, 0.3, 6], "bronce", Vector3(0, -0.15, 0))
	_q(l, "campana", "badajo", Vector3(0, -0.36, 0), NULO, "cono", [0.17, 0.08, 0.22, 14], "bronce")
	_q(l, "lengua", "campana", Vector3(0, -0.13, 0), NULO, "esfera", [0.06], "coral")
	_q(l, "torre_*", "nave", Vector3(0.52, 0.1, -0.66), NULO, "cono", [0.2, 0.16, 1.2, 10], "coral", Vector3(0, 0.6, 0))
	_q(l, "aguja_*", "torre_*", Vector3(0, 1.18, 0), NULO, "cono", [0.22, 0.0, 0.5, 8], "cal", Vector3(0, 0.25, 0))
	_q(l, "ventana_*", "torre_*", Vector3(0, 0.92, -0.15), NULO, "capsula", [0.05, 0.24], "sol")
	_q(l, "rama_*", "torre_*", Vector3(0.12, 0.6, 0.05), Vector3(0, 0, -50), "cono", [0.07, 0.02, 0.42, 6], "coral_viejo", Vector3(0, 0.2, 0))
	_q(l, "brote_*", "rama_*", Vector3(0, 0.28, 0), Vector3(0, 0, 46), "cono", [0.045, 0.012, 0.28, 6], "coral", Vector3(0, 0.13, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "nave", Vector3(0.5, 0.34, -0.48 + 0.5 * k), Vector3(0, 0, 40), 0.56, 0.13, 0.1, "cal_vieja")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.54, 0), Vector3(0, 0, -40), 0.88, 0.12, 0.17, "coral_viejo")
	for k in 3: # los fieles: percebes arrodillados en el tejado
		_q(l, "fiel_%d" % k, "techo", Vector3(0.24 * (1 if k % 2 == 0 else -1), 0.22, -0.4 + 0.4 * k), NULO, "capsula", [0.07, 0.24], "sal")
	_aro(l, "techo", Vector3(0, 0.62, -0.2), 0.24)


## Bogavante con un reloj de loza por caparazón: la pinza chica es el minutero y la grande, la campanada.
static func _bogavante(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.46, 0), NULO, "esfera", [0.34, 0.5], "quitina", NULO, NULO, Vector3(0.9, 0.9, 1.35))
	_q(l, "coselete", "cuerpo", Vector3(0, 0.08, 0.02), NULO, "esfera", [0.33, 0.46], "piel_azul", NULO, NULO, Vector3(0.95, 0.85, 1.2))
	_q(l, "esfera", "cuerpo", Vector3(0, 0.36, 0.1), Vector3(38, 0, 0), "cono", [0.38, 0.38, 0.07, 20], "loza", NULO, Vector3(90, 0, 0))
	_q(l, "marco", "esfera", NULO, NULO, "toro", [0.35, 0.42], "bronce", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "hora_%d" % k, "esfera", Vector3(sin(TAU * k / 6.0) * 0.29, cos(TAU * k / 6.0) * 0.29, -0.036), Vector3(0, 0, -60 * k), "caja", [0.03, 0.09, 0.02], "azul")
	_q(l, "aguja_chica", "esfera", Vector3(0, 0, -0.045), Vector3(0, 0, 50), "caja", [0.035, 0.18, 0.015], "pupila", Vector3(0, 0.08, 0))
	_q(l, "aguja_grande", "esfera", Vector3(0, 0, -0.055), Vector3(0, 0, -20), "caja", [0.025, 0.27, 0.015], "lacre", Vector3(0, 0.12, 0))
	_q(l, "eje", "esfera", Vector3(0, 0, -0.06), NULO, "esfera", [0.035], "oro")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.4), NULO, "cono", [0.2, 0.06, 0.3, 10], "quitina", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "tallo_*", "cabeza", Vector3(0.09, 0.08, -0.08), Vector3(-20, 0, -14), "cono", [0.02, 0.016, 0.14, 6], "quitina", Vector3(0, 0.06, 0))
	_q(l, "ojo_*", "tallo_*", Vector3(0, 0.14, 0), NULO, "esfera", [0.04], "ojo")
	_q(l, "antena_*", "cabeza", Vector3(0.05, 0.04, -0.2), Vector3(-50, 0, -24), "cono", [0.014, 0.003, 0.8, 5], "quitina_roja", Vector3(0, 0.39, 0))
	for k in 4:
		var padre := "cuerpo" if k == 0 else "cola_%d" % (k - 1)
		_q(l, "cola_%d" % k, padre, Vector3(0, 0, 0.4) if k == 0 else Vector3(0, 0, 0.17), Vector3(-10, 0, 0), "esfera", [0.24 - 0.025 * k, 0.34 - 0.03 * k], "quitina" if k % 2 == 0 else "piel_azul", Vector3(0, 0, 0.06), NULO, Vector3(1, 0.8, 0.7))
	for k in 3:
		_q(l, "abanico_%d" % k, "cola_3", Vector3(0, 0, 0.14), Vector3(0, -34 + 34 * k, 0), "caja", [0.13, 0.03, 0.26], "quitina_roja", Vector3(0, 0, 0.12))
	_q(l, "brazo_d", "cuerpo", Vector3(0.24, 0.02, -0.3), Vector3(0, -34, 0), "capsula", [0.08, 0.36], "quitina", Vector3(0, 0, -0.15), Vector3(90, 0, 0))
	_q(l, "maza", "brazo_d", Vector3(0, 0, -0.32), Vector3(0, 46, 0), "esfera", [0.2, 0.5], "piel_azul", Vector3(0, 0, -0.2), Vector3(90, 0, 0), Vector3(0.95, 1, 0.75))
	_q(l, "dedo", "maza", Vector3(-0.1, 0.02, -0.36), Vector3(0, -8, 0), "cono", [0.08, 0.01, 0.34, 7], "nacar", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "pulgar", "maza", Vector3(0.09, 0.0, -0.36), Vector3(0, 10, 0), "cono", [0.07, 0.01, 0.28, 7], "nacar", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "brazo_i", "cuerpo", Vector3(-0.24, 0.0, -0.3), Vector3(0, 30, 0), "capsula", [0.05, 0.34], "quitina", Vector3(0, 0, -0.15), Vector3(90, 0, 0))
	_q(l, "minutero", "brazo_i", Vector3(0, 0, -0.3), Vector3(0, -34, 0), "cono", [0.07, 0.008, 0.5, 8], "nacar_azul", Vector3(0, 0, -0.22), Vector3(-90, 0, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.04, -0.14 + 0.2 * k), Vector3(0, -14 + 18 * k, 62), 0.34, 0.045, 0.032, "quitina")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.33, 0), Vector3(0, 0, -56), 0.27, 0.032, 0.008, "quitina_roja")
	_aro(l, "esfera", Vector3(0, 0.54, 0), 0.12)


## Cántaro al que le tapiaron la boca. Lo que calló le abrió la panza en grietas que dibujan un delta.
static func _cantaro(l: Array) -> void:
	_q(l, "panza", "raiz", Vector3(0, 0.78, 0), NULO, "esfera", [0.52, 1.0], "arcilla")
	_q(l, "culo", "panza", Vector3(0, -0.4, 0), NULO, "cono", [0.26, 0.4, 0.24, 16], "barro")
	_q(l, "hombros", "panza", Vector3(0, 0.36, 0), NULO, "cono", [0.42, 0.18, 0.26, 16], "arcilla")
	_q(l, "cuello", "panza", Vector3(0, 0.46, 0), NULO, "cono", [0.18, 0.2, 0.26, 14], "arcilla", Vector3(0, 0.12, 0))
	_q(l, "labio", "cuello", Vector3(0, 0.25, 0), NULO, "toro", [0.16, 0.25], "barro")
	_q(l, "tapon", "cuello", Vector3(0, 0.26, 0), Vector3(4, 20, 3), "cono", [0.2, 0.15, 0.12, 9], "cal_vieja", Vector3(0, 0.03, 0))
	_q(l, "faja", "panza", Vector3(0, 0.22, 0), NULO, "toro", [0.43, 0.51], "azul")
	_q(l, "faja_b", "panza", Vector3(0, 0.31, 0), NULO, "toro", [0.38, 0.44], "loza")
	_q(l, "ojo_*", "cuello", Vector3(0.075, 0.13, -0.17), NULO, "esfera", [0.036], "lagrima")
	# El delta: un tronco que se abre en dos y después en cuatro.
	_q(l, "grieta", "panza", Vector3(0, 0.08, -0.5), Vector3(4, 0, 0), "caja", [0.055, 0.24, 0.05], "agua_viva")
	_q(l, "brazo_rio_*", "panza", Vector3(0.09, -0.11, -0.49), Vector3(-8, -10, 36), "caja", [0.04, 0.24, 0.05], "agua_viva")
	_q(l, "boca_rio_*", "panza", Vector3(0.23, -0.24, -0.37), Vector3(-26, -30, 50), "caja", [0.03, 0.18, 0.05], "lagrima")
	_q(l, "boca_mar_*", "panza", Vector3(0.09, -0.29, -0.4), Vector3(-34, -8, -12), "caja", [0.03, 0.18, 0.05], "lagrima")
	_q(l, "asa_*", "panza", Vector3(0.44, 0.26, 0), Vector3(0, 0, 12), "toro", [0.11, 0.18], "barro", NULO, Vector3(90, 0, 0))
	_tramo(l, "brazo_*", "asa_*", Vector3(0.14, -0.04, 0), Vector3(8, 0, 10), 0.36, 0.08, 0.065, "arcilla")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.35, 0), Vector3(34, 0, -14), 0.32, 0.075, 0.1, "barro")
	for k in 3:
		_q(l, "tiesto_*%d" % k, "antebrazo_*", Vector3(-0.06 + 0.06 * k, -0.3, -0.02), Vector3(0, 0, -14 + 14 * k), "prisma", [0.08, 0.2, 0.05], "arcilla", Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	_tramo(l, "muslo_*", "culo", Vector3(0.17, -0.02, 0), NULO, 0.18, 0.13, 0.12, "barro")
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.17, 0), NULO, "cono", [0.17, 0.12, 0.18, 9], "arcilla", Vector3(0, -0.09, -0.02))
	_q(l, "charco", "raiz", Vector3(0, 0.03, -0.3), NULO, "cono", [0.22, 0.2, 0.02, 14], "agua")
	_q(l, "chorro", "charco", Vector3(0, 0.18, 0.0), NULO, "cono", [0.018, 0.012, 0.4, 6], "agua", Vector3(0, 0.02, 0))
	_aro(l, "cuello", Vector3(0, 0.44, 0), 0.18)


## Caracola que camina con la espira en alto. Sopla siempre la misma nota y lleva platos para ver si alguno le contesta.
static func _caracola(l: Array) -> void:
	_q(l, "pie", "raiz", Vector3(0, 0.12, 0.05), NULO, "esfera", [0.42, 0.24], "carne", NULO, NULO, Vector3(0.8, 1, 1.35))
	_q(l, "borde", "pie", Vector3(0, -0.04, 0), NULO, "toro", [0.3, 0.42], "panza", NULO, NULO, Vector3(0.85, 1, 1.4))
	_q(l, "concha", "pie", Vector3(0, 0.44, 0.08), Vector3(16, 0, 0), "esfera", [0.42, 0.78], "nacar")
	for k in 5: # cada vuelta de la espira es más chica y gira un poco más
		var padre := "concha" if k == 0 else "vuelta_%d" % (k - 1)
		_q(l, "vuelta_%d" % k, padre, Vector3(0.02, 0.3 if k == 0 else 0.17, 0.03), Vector3(4, 30, -4), "cono", [0.33 - 0.06 * k, 0.24 - 0.055 * k, 0.2, 12], "nacar" if k % 2 == 0 else "loza")
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "pua_%d" % k, "concha", Vector3(cos(a) * 0.34, 0.2, sin(a) * 0.34), Vector3(sin(a) * 58, 0, -cos(a) * 58), "cono", [0.05, 0.004, 0.24, 6], "loza", Vector3(0, 0.08, 0))
	_q(l, "bocina", "concha", Vector3(0, -0.02, -0.32), Vector3(-10, 0, 0), "cono", [0.16, 0.34, 0.4, 16], "nacar", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "labio", "bocina", Vector3(0, 0, -0.34), NULO, "toro", [0.29, 0.37], "coral", NULO, Vector3(90, 0, 0))
	_q(l, "garganta", "bocina", Vector3(0, 0, -0.33), NULO, "cono", [0.3, 0.3, 0.02, 16], "carne", NULO, Vector3(90, 0, 0))
	_q(l, "nota", "garganta", Vector3(0, 0, -0.03), NULO, "esfera", [0.09], "agua_viva")
	_q(l, "tallo_*", "pie", Vector3(0.24, 0.08, -0.38), Vector3(-26, 0, -26), "cono", [0.045, 0.028, 0.34, 8], "carne", Vector3(0, 0.16, 0))
	_q(l, "ojo_*", "tallo_*", Vector3(0, 0.34, 0), NULO, "esfera", [0.055], "ojo")
	for k in 3: # la vajilla que va probando
		_q(l, "plato_%d" % k, "concha", Vector3(-0.4 + 0.02 * k, 0.02 - 0.07 * k, 0.1), Vector3(0, 0, 74 - 6 * k), "cono", [0.12, 0.18, 0.04, 16], "loza" if k % 2 == 0 else "azul")
	_q(l, "soga", "concha", Vector3(0, -0.02, 0.04), Vector3(0, 0, 10), "toro", [0.4, 0.44], "soga")
	_q(l, "cola", "pie", Vector3(0, -0.02, 0.48), NULO, "cono", [0.2, 0.02, 0.44, 10], "carne", Vector3(0, -0.02, 0.18), Vector3(90, 0, 0), Vector3(1, 1, 0.4))
	_aro(l, "vuelta_4", Vector3(0, 0.22, 0), 0.12)


## Ermitaño mudado a un dedal de plata: se pegó piedras de vidrio para pasar por joya y lleva una aguja enhebrada por pinza.
static func _ermitanio(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.36, -0.16), NULO, "esfera", [0.24, 0.36], "quitina_roja", NULO, NULO, Vector3(1.1, 0.85, 1.1))
	_q(l, "dedal", "cuerpo", Vector3(0, 0.16, 0.24), Vector3(48, 0, 0), "cono", [0.38, 0.26, 0.72, 20], "plata", Vector3(0, 0.2, 0))
	_q(l, "domo", "dedal", Vector3(0, 0.55, 0), NULO, "esfera", [0.265, 0.34], "plata")
	_q(l, "ribete", "dedal", Vector3(0, -0.15, 0), NULO, "toro", [0.34, 0.43], "oro")
	_q(l, "cenefa", "dedal", Vector3(0, 0.0, 0), NULO, "toro", [0.33, 0.38], "plata_vieja")
	for f in 2: # los hoyitos del dedal
		for k in 6:
			var a := TAU * (k + 0.5 * f) / 6.0
			_q(l, "hoyo_%d%d" % [f, k], "dedal", Vector3(cos(a) * (0.325 - 0.03 * f), 0.17 + 0.19 * f, sin(a) * (0.325 - 0.03 * f)), NULO, "esfera", [0.036], "plata_vieja")
	for k in 3:
		_q(l, "gema_%d" % k, "dedal", Vector3(-0.2 + 0.2 * k, -0.02, 0.32 - 0.07 * absf(k - 1.0)), Vector3(0, 0, 45), "caja", [0.09, 0.09, 0.07], ["agua_viva", "ojo_rojo", "sol"][k])
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.2), NULO, "esfera", [0.13, 0.22], "quitina_roja")
	_q(l, "tallo_*", "cabeza", Vector3(0.06, 0.07, -0.04), Vector3(-16, 0, -12), "cono", [0.02, 0.015, 0.2, 6], "carne", Vector3(0, 0.09, 0))
	_q(l, "ojo_*", "tallo_*", Vector3(0, 0.2, 0), NULO, "esfera", [0.04], "ojo")
	_q(l, "antena_*", "cabeza", Vector3(0.03, 0.04, -0.09), Vector3(-60, 0, -30), "cono", [0.01, 0.003, 0.4, 5], "hilo", Vector3(0, 0.19, 0))
	_q(l, "brazo_i", "cuerpo", Vector3(-0.2, -0.02, -0.12), Vector3(0, 26, 0), "capsula", [0.06, 0.28], "quitina_roja", Vector3(0, 0, -0.11), Vector3(90, 0, 0))
	_q(l, "pinza", "brazo_i", Vector3(0, 0, -0.24), Vector3(0, -40, 0), "esfera", [0.12, 0.3], "carne", Vector3(0, 0, -0.1), Vector3(90, 0, 0), Vector3(1, 1, 0.75))
	_q(l, "dedo_a", "pinza", Vector3(-0.05, 0, -0.2), Vector3(0, 10, 0), "cono", [0.045, 0.006, 0.2, 6], "nacar", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	_q(l, "dedo_b", "pinza", Vector3(0.05, 0, -0.2), Vector3(0, -12, 0), "cono", [0.04, 0.006, 0.17, 6], "nacar", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "brazo_d", "cuerpo", Vector3(0.2, -0.02, -0.12), Vector3(0, -22, 0), "capsula", [0.05, 0.28], "quitina_roja", Vector3(0, 0, -0.11), Vector3(90, 0, 0))
	_q(l, "aguja", "brazo_d", Vector3(0, 0, -0.24), Vector3(0, 24, 0), "cono", [0.026, 0.002, 0.7, 7], "plata", Vector3(0, 0, -0.26), Vector3(-90, 0, 0))
	_q(l, "ojal", "aguja", Vector3(0, 0.03, 0.06), NULO, "toro", [0.02, 0.045], "plata")
	_q(l, "hebra", "ojal", Vector3(0, 0, 0.03), Vector3(-30, 0, 0), "cono", [0.004, 0.01, 0.36, 5], "hilo", Vector3(0, 0, 0.17), Vector3(-90, 0, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.04, -0.06 + 0.12 * k), Vector3(0, -20 + 22 * k, 66), 0.3, 0.04, 0.028, "quitina_roja")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.29, 0), Vector3(0, 0, -58), 0.2, 0.028, 0.006, "carne")
	_aro(l, "domo", Vector3(0, 0.26, 0), 0.14)


## Esponja con fiebre: se guardó el calor de cien veranos y anda abrigada, por las dudas.
static func _esponja(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.67, 0), NULO, "capsula", [0.46, 1.06], "esponja", Vector3(0, 0.1, 0), NULO, Vector3(1.1, 1, 1))
	_q(l, "bulto_*", "cuerpo", Vector3(0.34, -0.12, 0.12), Vector3(0, 0, 12), "esfera", [0.28, 0.52], "esponja")
	_q(l, "joroba", "cuerpo", Vector3(0.05, 0.24, 0.3), NULO, "esfera", [0.27, 0.5], "esponja")
	for k in 3: # las chimeneas por donde respira
		var x := -0.24 + 0.24 * k
		_q(l, "tubo_%d" % k, "cuerpo", Vector3(x, 0.5 + 0.08 * (k % 2), 0.02 * k), Vector3(8 - 8 * k, 0, 16 - 16 * k), "cono", [0.15, 0.13, 0.4, 12], "esponja", Vector3(0, 0.16, 0))
		_q(l, "boca_tubo_%d" % k, "tubo_%d" % k, Vector3(0, 0.36, 0), NULO, "toro", [0.08, 0.15], "esponja_honda")
		_q(l, "brasa_%d" % k, "tubo_%d" % k, Vector3(0, 0.34, 0), NULO, "cono", [0.1, 0.1, 0.03, 12], "fiebre")
	var poros := [[-0.24, 0.3, 0.07], [0.27, 0.26, 0.055], [0.12, -0.24, 0.075], [-0.2, -0.2, 0.05], [0.33, -0.06, 0.045], [-0.36, 0.05, 0.05]]
	for k in 6:
		var q: Array = poros[k]
		var z: float = -0.45 + absf(q[0]) * 0.42 + maxf(0.0, -0.12 - q[1]) * 0.4
		_q(l, "poro_%d" % k, "cuerpo", Vector3(q[0], q[1], z), NULO, "esfera", [q[2]], "esponja_honda" if k % 2 == 0 else "fiebre", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "ojo_*", "cuerpo", Vector3(0.15, 0.17, -0.42), NULO, "esfera", [0.06], "ojo")
	_q(l, "parpado_*", "ojo_*", Vector3(0, 0.035, -0.005), Vector3(-10, 0, 16), "caja", [0.15, 0.05, 0.1], "esponja_honda")
	_q(l, "boca", "cuerpo", Vector3(0, 0.0, -0.44), NULO, "capsula", [0.045, 0.22], "esponja_honda", NULO, Vector3(0, 0, 90))
	_q(l, "termometro", "boca", Vector3(0.06, 0, -0.02), Vector3(0, 0, -64), "cono", [0.018, 0.018, 0.32, 8], "cristal_sal", Vector3(0, 0.14, 0))
	_q(l, "mercurio", "termometro", Vector3(0, 0.1, 0), NULO, "cono", [0.01, 0.01, 0.3, 6], "ojo_rojo", Vector3(0, 0.08, 0))
	_q(l, "bufanda", "cuerpo", Vector3(0, -0.06, 0), Vector3(-6, 0, 4), "toro", [0.42, 0.57], "lana", NULO, NULO, Vector3(1.08, 1.2, 1))
	_q(l, "punta_0", "bufanda", Vector3(-0.3, -0.02, -0.42), Vector3(6, 0, -8), "caja", [0.17, 0.3, 0.05], "lana", Vector3(0, -0.14, 0))
	_q(l, "punta_1", "punta_0", Vector3(0, -0.28, 0), Vector3(6, 0, 0), "caja", [0.17, 0.05, 0.055], "lienzo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.34, -0.2 + 0.42 * k), Vector3(0, 0, 4), 0.28, 0.17, 0.19, "esponja_honda")
	_q(l, "brazo_*", "cuerpo", Vector3(0.46, 0.08, -0.12), Vector3(20, 0, 26), "capsula", [0.13, 0.46], "esponja", Vector3(0, -0.17, 0))
	_q(l, "puno_*", "brazo_*", Vector3(0, -0.38, 0), NULO, "esfera", [0.17, 0.3], "esponja_honda")
	_aro(l, "cuerpo", Vector3(0, 1.0, 0), 0.24)


## Estrella de mar parada en dos puntas. Donde le faltaba el quinto brazo le creció una mano de nácar que no es suya.
static func _estrella(l: Array) -> void:
	_q(l, "centro", "raiz", Vector3(0, 0.98, 0), NULO, "esfera", [0.33, 0.62], "coral", NULO, NULO, Vector3(1, 1, 0.55))
	_q(l, "boton", "centro", Vector3(0, 0, -0.16), NULO, "toro", [0.13, 0.21], "coral_viejo", NULO, Vector3(90, 0, 0))
	_q(l, "boca", "boton", Vector3(0, 0, -0.01), NULO, "esfera", [0.12], "pupila", NULO, NULO, Vector3(1, 1, 0.3))
	for k in 5:
		_q(l, "diente_%d" % k, "boton", Vector3(sin(TAU * k / 5.0) * 0.11, cos(TAU * k / 5.0) * 0.11, -0.03), Vector3(0, 0, 180 - 72 * k), "cono", [0.032, 0.003, 0.1, 5], "marfil", Vector3(0, 0.03, 0))
	_q(l, "cima", "centro", Vector3(0, 0.22, 0), NULO, "cono", [0.21, 0.1, 0.42, 10], "coral", Vector3(0, 0.2, 0), NULO, Vector3(1, 1, 0.65))
	_q(l, "punta", "cima", Vector3(0, 0.38, 0), Vector3(-10, 0, 0), "cono", [0.1, 0.03, 0.3, 9], "coral_viejo", Vector3(0, 0.14, 0), NULO, Vector3(1, 1, 0.8))
	_q(l, "ojo", "punta", Vector3(0, 0.29, -0.02), NULO, "esfera", [0.06], "ojo")
	for k in 3:
		_q(l, "ventosa_c%d" % k, "cima", Vector3(0, 0.06 + 0.13 * k, -0.115 + 0.018 * k), NULO, "toro", [0.018, 0.05 - 0.008 * k], "nacar", NULO, Vector3(90, 0, 0))
	_q(l, "muslo_*", "centro", Vector3(0.17, -0.18, 0), Vector3(0, 0, 18), "cono", [0.13, 0.2, 0.46, 10], "coral", Vector3(0, -0.2, 0), NULO, Vector3(1, 1, 0.7))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.4, 0), Vector3(0, 0, -8), "cono", [0.05, 0.13, 0.44, 10], "coral_viejo", Vector3(0, -0.19, 0), NULO, Vector3(1, 1, 0.8))
	for k in 2:
		_q(l, "ventosa_*%d" % k, "muslo_*", Vector3(0, -0.12 - 0.15 * k, -0.115 + 0.012 * k), NULO, "toro", [0.018, 0.05], "nacar", NULO, Vector3(90, 0, 0))
	_q(l, "brazo_i", "centro", Vector3(-0.24, 0.1, 0), Vector3(0, 0, -76), "cono", [0.11, 0.19, 0.42, 10], "coral", Vector3(0, -0.19, 0), NULO, Vector3(1, 1, 0.7))
	_q(l, "codo_i", "brazo_i", Vector3(0, -0.38, 0), Vector3(0, 0, 20), "cono", [0.03, 0.11, 0.38, 10], "coral_viejo", Vector3(0, -0.17, 0), NULO, Vector3(1, 1, 0.8))
	# La mano ajena: muñeca atada, palma y cinco dedos con uñas de concha.
	_q(l, "munon", "centro", Vector3(0.25, 0.1, 0), Vector3(0, 0, 70), "cono", [0.12, 0.18, 0.2, 10], "coral_viejo", Vector3(0, -0.08, 0), NULO, Vector3(1, 1, 0.75))
	_q(l, "venda", "munon", Vector3(0, -0.16, 0), NULO, "toro", [0.08, 0.14], "hilo")
	_tramo(l, "muneca", "munon", Vector3(0, -0.16, 0), Vector3(10, 0, -14), 0.3, 0.09, 0.075, "nacar")
	_q(l, "palma", "muneca", Vector3(0, -0.3, 0), Vector3(8, 0, 0), "caja", [0.24, 0.24, 0.1], "nacar", Vector3(0, -0.1, 0))
	for k in 4:
		_tramo(l, "dedo_%d" % k, "palma", Vector3(-0.09 + 0.06 * k, -0.21, 0), Vector3(14, 0, -9 + 6 * k), 0.17, 0.034, 0.028, "nacar")
		_tramo(l, "una_%d" % k, "dedo_%d" % k, Vector3(0, -0.16, 0), Vector3(24, 0, 0), 0.15, 0.028, 0.004, "nacar_azul")
	_tramo(l, "pulgar", "palma", Vector3(-0.12, -0.08, 0), Vector3(16, 0, -48), 0.18, 0.036, 0.014, "nacar")
	_aro(l, "punta", Vector3(0, 0.44, 0), 0.12)


## Garrafa de vidrio en su canasto. Al cuello lleva las cuentas del tributo, y las cuentas aprendieron a agarrar.
static func _garrafa(l: Array) -> void:
	_q(l, "cesto", "raiz", Vector3(0, 0.42, 0), NULO, "cono", [0.34, 0.45, 0.42, 16], "mimbre")
	for k in 3:
		_q(l, "trenza_%d" % k, "cesto", Vector3(0, -0.17 + 0.17 * k, 0), NULO, "toro", [0.33 + 0.045 * k, 0.4 + 0.045 * k], "soga")
	_q(l, "vidrio", "cesto", Vector3(0, 0.3, 0), NULO, "esfera", [0.44, 0.84], "vidrio")
	_q(l, "llanto", "vidrio", Vector3(0, -0.08, 0), NULO, "esfera", [0.36, 0.5], "agua")
	for k in 3:
		_q(l, "lagrima_%d" % k, "llanto", Vector3(sin(k * 2.1) * 0.16, 0.05 - 0.09 * k, cos(k * 2.1) * 0.16), NULO, "esfera", [0.055], "lagrima")
	_q(l, "cuello", "vidrio", Vector3(0, 0.36, 0), Vector3(-4, 0, 0), "cono", [0.17, 0.1, 0.42, 14], "vidrio", Vector3(0, 0.2, 0))
	_q(l, "gollete", "cuello", Vector3(0, 0.41, 0), NULO, "toro", [0.07, 0.14], "vidrio")
	_q(l, "corcho", "cuello", Vector3(0, 0.44, 0), NULO, "cono", [0.085, 0.1, 0.14, 10], "madera")
	_q(l, "sello", "corcho", Vector3(0, 0.07, 0), NULO, "cono", [0.11, 0.08, 0.05, 10], "lacre")
	_q(l, "ojo_*", "cuello", Vector3(0.05, 0.26, -0.115), NULO, "esfera", [0.034], "ojo")
	for k in 7: # el collar
		var a := TAU * k / 7.0
		_q(l, "cuenta_%d" % k, "cuello", Vector3(cos(a) * 0.19, 0.06 - 0.03 * sin(a), sin(a) * 0.19), NULO, "esfera", [0.075], "nacar" if k % 2 == 0 else "perla")
	for lado: String in ["i", "d"]: # dos hilos de perlas por brazos
		var s := -1.0 if lado == "i" else 1.0
		for k in 5:
			_q(l, "hilo_%s%d" % [lado, k], "cuello" if k == 0 else "hilo_%s%d" % [lado, k - 1], Vector3(0.27 * s, 0.03, 0) if k == 0 else Vector3(0, -0.125, 0), Vector3(8, 0, (34 if k == 0 else -7) * s), "esfera", [0.072 - 0.004 * k], "nacar" if k % 2 == 0 else "nacar_azul")
		_q(l, "dije_" + lado, "hilo_%s4" % lado, Vector3(0, -0.1, 0), NULO, "cono", [0.07, 0.01, 0.16, 8], "plata", Vector3(0, 0, 0))
	_q(l, "asa_*", "cesto", Vector3(0.45, 0.12, 0), NULO, "toro", [0.06, 0.1], "soga", NULO, Vector3(90, 0, 0))
	_q(l, "muslo_*", "cesto", Vector3(0.17, -0.18, 0), NULO, "cono", [0.1, 0.12, 0.14, 10], "mimbre", Vector3(0, -0.06, 0))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.12, 0), NULO, "cono", [0.14, 0.1, 0.13, 10], "madera", Vector3(0, -0.055, -0.03))
	_aro(l, "corcho", Vector3(0, 0.22, 0), 0.12)


## Madre de la salmuera: sube del altar envuelta en su propio peso de sal, con una cuna de espuma en brazos.
static func _madre(l: Array) -> void:
	_q(l, "falda", "raiz", Vector3(0, 0, 0), NULO, "cono", [0.66, 0.3, 1.05, 16], "sal", Vector3(0, 0.52, 0))
	_q(l, "espuma", "falda", Vector3(0, 0.06, 0), NULO, "toro", [0.5, 0.76], "velo")
	_q(l, "agua", "falda", Vector3(0, 0.03, 0), NULO, "cono", [0.84, 0.74, 0.05, 20], "agua")
	for k in 7:
		var a := TAU * k / 7.0 + 0.3
		_q(l, "terron_%d" % k, "falda", Vector3(cos(a) * 0.56, 0.06, sin(a) * 0.56), Vector3(sin(a) * 24, 0, -cos(a) * 24), "cono", [0.11, 0.01, 0.34 + 0.12 * (k % 3), 5], "cristal_sal", Vector3(0, 0.13 + 0.06 * (k % 3), 0))
	_q(l, "torso", "falda", Vector3(0, 1.0, 0), Vector3(-4, 0, 0), "cono", [0.27, 0.34, 0.56, 14], "nacar_azul", Vector3(0, 0.26, 0), NULO, Vector3(1, 1, 0.75))
	_q(l, "pecho", "torso", Vector3(0, 0.34, -0.14), NULO, "esfera", [0.1], "lagrima")
	_q(l, "cuello", "torso", Vector3(0, 0.52, 0), NULO, "cono", [0.12, 0.09, 0.18, 10], "nacar_azul", Vector3(0, 0.07, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.28, -0.02), Vector3(-10, 0, 0), "esfera", [0.17, 0.42], "nacar_azul")
	_q(l, "velo", "cabeza", Vector3(0, 0.04, 0.05), Vector3(8, 0, 0), "cono", [0.36, 0.14, 0.78, 14], "velo", Vector3(0, -0.2, 0.08))
	_q(l, "velo_0", "velo", Vector3(0, -0.56, 0.24), Vector3(6, 0, 0), "caja", [0.56, 0.5, 0.03], "velo", Vector3(0, -0.22, 0))
	_q(l, "velo_1", "velo_0", Vector3(0, -0.46, 0), Vector3(12, 0, 0), "caja", [0.68, 0.5, 0.03], "velo", Vector3(0, -0.23, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.065, 0.02, -0.14), NULO, "esfera", [0.034], "agua_viva")
	_q(l, "surco_*", "ojo_*", Vector3(0, -0.02, -0.01), Vector3(-8, 0, 0), "cono", [0.02, 0.01, 0.17, 6], "lagrima", Vector3(0, -0.08, 0))
	for k in 5:
		_q(l, "punta_%d" % k, "cabeza", Vector3(-0.12 + 0.06 * k, 0.16 - 0.03 * absf(k - 2.0), -0.04), Vector3(0, 0, 24 - 12 * k), "cono", [0.04, 0.004, 0.3 - 0.05 * absf(k - 2.0), 5], "cristal_sal", Vector3(0, 0.12, 0))
	_q(l, "hombro_*", "torso", Vector3(0.34, 0.44, 0), NULO, "esfera", [0.13], "sal")
	_tramo(l, "brazo_*", "hombro_*", Vector3(0.03, -0.04, 0), Vector3(26, 0, 6), 0.4, 0.09, 0.07, "nacar_azul")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.38, 0), Vector3(58, 0, -30), 0.36, 0.075, 0.055, "nacar_azul")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.37, 0), NULO, "esfera", [0.075, 0.18], "sal")
	_q(l, "cuna", "torso", Vector3(0, 0.02, -0.56), NULO, "capsula", [0.19, 0.66], "tabla", NULO, Vector3(0, 0, 90), Vector3(1, 1, 0.9))
	_q(l, "colcha", "cuna", Vector3(0, 0.1, 0), NULO, "capsula", [0.16, 0.56], "velo", NULO, Vector3(0, 0, 90))
	_q(l, "hijo", "cuna", Vector3(0.12, 0.2, 0), NULO, "esfera", [0.09], "lagrima")
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.17)


## Manta que encala paredes con la cola: vuela bajo, chorreando cal, y se le secó una costra blanca en el lomo.
static func _manta(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.35, 0), NULO, "esfera", [0.36, 0.3], "piel_oscura", NULO, NULO, Vector3(1, 1, 1.6))
	_q(l, "panza", "cuerpo", Vector3(0, -0.04, -0.04), NULO, "esfera", [0.33, 0.26], "panza", NULO, NULO, Vector3(0.95, 1, 1.5))
	_q(l, "costra", "cuerpo", Vector3(0.04, 0.1, 0.05), Vector3(0, 12, 0), "esfera", [0.27, 0.14], "cal", NULO, NULO, Vector3(1, 1, 1.5))
	for k in 3:
		_q(l, "chorreon_%d" % k, "cuerpo", Vector3(-0.2 + 0.2 * k, -0.1, 0.1 - 0.12 * (k % 2)), NULO, "cono", [0.012, 0.035, 0.24 + 0.08 * (k % 2), 7], "cal", Vector3(0, -0.12, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.26, 0, 0), Vector3(0, 0, 8), "caja", [0.46, 0.1, 0.92], "piel_oscura", Vector3(0.2, 0, 0.02))
	_q(l, "ala_b_*", "ala_*", Vector3(0.42, 0, 0.02), Vector3(0, -12, -6), "caja", [0.42, 0.07, 0.66], "piel_oscura", Vector3(0.18, 0, 0.02))
	_q(l, "ala_c_*", "ala_b_*", Vector3(0.38, 0, 0.04), Vector3(0, -18, -8), "prisma", [0.44, 0.4, 0.045], "piel_oscura", Vector3(0.18, 0, 0.03), Vector3(90, 0, -90))
	_q(l, "brochazo_*", "ala_*", Vector3(0.2, 0.05, 0.0), Vector3(0, 20, 0), "caja", [0.34, 0.03, 0.2], "cal")
	_q(l, "brochazo_b_*", "ala_b_*", Vector3(0.14, 0.035, 0.06), Vector3(0, -16, 0), "caja", [0.3, 0.025, 0.14], "cal")
	_q(l, "bajo_ala_*", "ala_*", Vector3(0.18, -0.05, 0.02), NULO, "caja", [0.4, 0.03, 0.8], "panza")
	_q(l, "cuerno_*", "cuerpo", Vector3(0.2, -0.02, -0.5), Vector3(0, 10, 0), "cono", [0.07, 0.025, 0.32, 8], "piel_oscura", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "boca", "cuerpo", Vector3(0, -0.04, -0.5), NULO, "caja", [0.3, 0.07, 0.12], "pupila")
	_q(l, "ojo_*", "cuerpo", Vector3(0.28, 0.05, -0.36), NULO, "esfera", [0.05], "ojo")
	for k in 3:
		_q(l, "agalla_*%d" % k, "panza", Vector3(0.14, -0.11, -0.16 + 0.12 * k), Vector3(0, 16, 0), "caja", [0.14, 0.03, 0.025], "coral_viejo")
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0, 0.52) if k == 0 else Vector3(0, 0, 0.27), Vector3(-4, 0, 0), "cono", [0.065 - 0.008 * k, 0.055 - 0.008 * k, 0.29, 8], "piel_oscura", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_q(l, "virola", "cola_4", Vector3(0, 0, 0.29), NULO, "caja", [0.2, 0.07, 0.08], "hojalata")
	_q(l, "cerdas", "virola", Vector3(0, 0, 0.03), NULO, "caja", [0.24, 0.08, 0.26], "cal", Vector3(0, 0, 0.13))
	_aro(l, "cuerpo", Vector3(0, 0.3, -0.1), 0.2)


## Noria que arrancó sus cimientos: la rueda con sus arcaduces entre dos pilares que ahora caminan, y la soga seca por lengua.
static func _noria(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 1.42, 0), NULO, "cono", [0.09, 0.09, 0.96, 10], "madera", NULO, Vector3(0, 0, 90))
	_q(l, "rueda", "eje", NULO, NULO, "toro", [0.74, 0.84], "madera", NULO, Vector3(0, 0, 90))
	_q(l, "aro_b", "rueda", NULO, NULO, "toro", [0.34, 0.4], "plata_vieja", NULO, Vector3(0, 0, 90))
	_q(l, "cubo", "rueda", NULO, NULO, "cono", [0.2, 0.2, 0.3, 14], "tabla", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "rayo_%d" % k, "rueda", NULO, Vector3(45 * k, 0, 0), "caja", [0.08, 1.56, 0.07], "tabla")
	for k in 8: # los arcaduces, cada uno con lo poco que trae
		var a := TAU * k / 8.0
		_q(l, "arcaduz_%d" % k, "rueda", Vector3(0, cos(a) * 0.8, sin(a) * 0.8), Vector3(rad_to_deg(a), 0, 0), "cono", [0.1, 0.14, 0.24, 10], "arcilla", Vector3(0, 0.02, 0.05), Vector3(70, 0, 0))
	_q(l, "pilar_*", "eje", Vector3(0.44, 0.02, 0), NULO, "caja", [0.2, 0.5, 0.36], "costra", Vector3(0, -0.06, 0))
	_q(l, "capa_*", "pilar_*", Vector3(0, 0.2, 0), NULO, "caja", [0.24, 0.1, 0.42], "sal")
	_q(l, "muslo_*", "pilar_*", Vector3(0, -0.28, 0), NULO, "caja", [0.2, 0.54, 0.32], "costra", Vector3(0, -0.24, 0))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.5, 0), NULO, "caja", [0.24, 0.52, 0.36], "cal_vieja", Vector3(0, -0.24, 0))
	_q(l, "cimiento_*", "pierna_*", Vector3(0, -0.48, -0.03), Vector3(0, 6, 0), "caja", [0.34, 0.16, 0.54], "costra", Vector3(0, -0.06, 0))
	for k in 2: # lo que arrancó de abajo
		_q(l, "raiz_*%d" % k, "cimiento_*", Vector3(0.12, -0.04, -0.12 + 0.28 * k), Vector3(0, 0, 66), "cono", [0.05, 0.008, 0.28, 6], "barro", Vector3(0, -0.12, 0), Vector3(180, 0, 0))
	_q(l, "ojo", "cubo", NULO, NULO, "esfera", [0.19], "ojo", NULO, NULO, Vector3(0.6, 1, 1))
	_q(l, "dintel", "eje", Vector3(0, 0.98, 0), NULO, "caja", [1.16, 0.12, 0.16], "madera")
	_q(l, "poste_*", "dintel", Vector3(0.5, -0.03, 0), NULO, "caja", [0.1, 0.82, 0.12], "madera", Vector3(0, -0.4, 0))
	_q(l, "mirada_*", "dintel", Vector3(0.2, 0, -0.09), NULO, "esfera", [0.055], "agua_viva")
	_tramo(l, "soga_0", "dintel", Vector3(0, -0.04, -0.08), Vector3(38, 0, 0), 0.34, 0.035, 0.03, "soga")
	_tramo(l, "soga_1", "soga_0", Vector3(0, -0.33, 0), Vector3(-30, 0, 0), 0.34, 0.03, 0.03, "soga")
	_q(l, "balde", "soga_1", Vector3(0, -0.4, 0), NULO, "cono", [0.1, 0.14, 0.2, 12], "hojalata")
	_aro(l, "dintel", Vector3(0, 0.22, 0), 0.2)


## Ostra cerrada sobre el último grano dulce. Camina aplaudiendo: abre, se tira para adelante y muerde el piso.
static func _ostra(l: Array) -> void:
	_q(l, "valva", "raiz", Vector3(0, 0.2, 0.36), Vector3(4, 0, 0), "esfera", [0.6, 0.36], "costra", Vector3(0, 0, -0.42), NULO, Vector3(1, 1, 0.9))
	_q(l, "cuenco", "valva", Vector3(0, 0.05, -0.42), NULO, "esfera", [0.53, 0.28], "nacar", NULO, NULO, Vector3(1, 1, 0.9))
	_q(l, "tapa", "valva", Vector3(0, 0.12, 0), Vector3(26, 0, 0), "esfera", [0.6, 0.34], "costra", Vector3(0, 0.05, -0.42), NULO, Vector3(1, 1, 0.9))
	_q(l, "forro", "tapa", Vector3(0, 0.02, -0.42), NULO, "esfera", [0.53, 0.26], "nacar", NULO, NULO, Vector3(1, 1, 0.9))
	for k in 5: # las costillas de la concha, en abanico
		_q(l, "estria_%d" % k, "tapa", Vector3(0, 0.16, 0.0), Vector3(0, -44 + 22 * k, 0), "capsula", [0.06, 0.74], "coral_viejo" if k % 2 == 0 else "sal", Vector3(0, 0.0, -0.42), Vector3(90, 0, 0))
	for k in 6:
		var x := -0.4 + 0.16 * k
		_q(l, "diente_%d" % k, "tapa", Vector3(x, 0.03, -0.84 + absf(x) * 0.55), NULO, "cono", [0.06, 0.006, 0.17, 5], "marfil", Vector3(0, -0.06, 0), Vector3(180, 0, 0))
	for k in 5:
		var x := -0.32 + 0.16 * k
		_q(l, "diente_b%d" % k, "valva", Vector3(x, 0.05, -0.86 + absf(x) * 0.5), NULO, "cono", [0.055, 0.006, 0.16, 5], "marfil", Vector3(0, 0.05, 0))
	_q(l, "carne", "cuenco", Vector3(0, 0.1, 0.06), NULO, "esfera", [0.36, 0.2], "carne")
	_q(l, "manto_*", "cuenco", Vector3(0.3, 0.1, 0.0), Vector3(0, 12, 10), "capsula", [0.06, 0.5], "coral", NULO, Vector3(90, 0, 0))
	_q(l, "grano", "carne", Vector3(0, 0.16, -0.06), NULO, "esfera", [0.14], "perla")
	_q(l, "brillo", "grano", Vector3(0, 0.0, -0.08), NULO, "esfera", [0.075], "sol")
	_q(l, "ojo_*", "carne", Vector3(0.17, 0.13, -0.12), NULO, "esfera", [0.05], "ojo_rojo")
	_q(l, "charnela", "valva", Vector3(0, 0.08, 0.06), NULO, "capsula", [0.1, 0.5], "coral_viejo", NULO, Vector3(0, 0, 90))
	_q(l, "percebe_*", "tapa", Vector3(0.36, 0.17, -0.28), Vector3(0, 0, -34), "cono", [0.09, 0.045, 0.12, 7], "cal_vieja", Vector3(0, 0.03, 0))
	_q(l, "alga", "tapa", Vector3(0.2, 0.18, -0.1), Vector3(30, 0, -30), "cono", [0.03, 0.004, 0.36, 5], "musgo", Vector3(0, 0.16, 0))
	_q(l, "pie", "raiz", Vector3(0, 0.05, -0.06), NULO, "esfera", [0.34, 0.14], "carne")
	_aro(l, "tapa", Vector3(0, 0.36, -0.4), 0.22)


## Pepino de mar con dentadura prestada: camina sobre filas de muelas y tiene más dientes que hambre.
static func _pepino(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.42, 0), NULO, "capsula", [0.31, 0.8], "marfil", NULO, Vector3(90, 0, 0))
	_q(l, "torso", "cuerpo", Vector3(0, 0.03, -0.3), Vector3(16, 0, 0), "capsula", [0.3, 0.72], "marfil", Vector3(0, 0, -0.18), Vector3(90, 0, 0))
	_q(l, "cola", "cuerpo", Vector3(0, -0.01, 0.34), Vector3(-6, 0, 0), "capsula", [0.27, 0.68], "marfil", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "cola_b", "cola", Vector3(0, 0, 0.38), Vector3(-14, 0, 0), "cono", [0.22, 0.07, 0.36, 12], "panza", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	for k in 4:
		var p: String = ["torso", "cuerpo", "cola", "cola"][k]
		_q(l, "anillo_%d" % k, p, Vector3(0, 0, [-0.16, 0.02, 0.0, 0.28][k]), NULO, "toro", [0.24 - 0.01 * k, 0.335 - 0.012 * k], "panza", NULO, Vector3(90, 0, 0))
	for k in 5: # muelas en el lomo
		var p: String = ["torso", "torso", "cuerpo", "cola", "cola"][k]
		_q(l, "muela_*%d" % k, p, Vector3(0.12, 0.26 - 0.012 * k, [-0.3, -0.04, 0.03, 0.04, 0.24][k]), Vector3(0, 0, -18), "cono", [0.065, 0.03, 0.15, 6], "hueso", Vector3(0, 0.03, 0))
	_q(l, "boca", "torso", Vector3(0, 0, -0.5), NULO, "toro", [0.14, 0.27], "carne", NULO, Vector3(90, 0, 0))
	_q(l, "garganta", "boca", Vector3(0, 0, 0.02), NULO, "cono", [0.2, 0.2, 0.04, 14], "pupila", NULO, Vector3(90, 0, 0))
	for k in 8:
		var a := TAU * k / 8.0
		_q(l, "colmillo_%d" % k, "boca", Vector3(cos(a) * 0.18, sin(a) * 0.18, -0.05), Vector3(sin(a) * 28, -cos(a) * -28, 0), "cono", [0.04, 0.004, 0.18, 6], "marfil", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_q(l, "ramita_%d" % k, "boca", Vector3(cos(a) * 0.25, sin(a) * 0.25, -0.02), Vector3(sin(a) * 40, -cos(a) * 40, 0), "cono", [0.035, 0.01, 0.3, 6], "coral", Vector3(0, 0, -0.13), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "torso", Vector3(0.17, 0.24, -0.38), NULO, "esfera", [0.045], "ojo")
	for k in 4:
		var p: String = ["torso", "cuerpo", "cuerpo", "cola"][k]
		_tramo(l, "pata_*%d" % k, p, Vector3(0.17, -0.17, [-0.1, -0.12, 0.16, 0.16][k]), Vector3(0, 0, 8), [0.2, 0.22, 0.22, 0.2][k], 0.08, 0.06, "hueso")
	_aro(l, "torso", Vector3(0, 0.46, -0.1), 0.15)


## Pez hecho de exvotos de lata: cada escama es una promesa clavada. Nada a la altura de quien reza de rodillas.
static func _exvoto(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.3, 0), NULO, "esfera", [0.36, 0.86], "madera", NULO, NULO, Vector3(0.62, 1, 1.45))
	for f in 3: # corazones, ojos y piernas de lata, en hileras
		for k in 3:
			_q(l, "lata_*%d%d" % [f, k], "cuerpo", Vector3(0.215 - 0.03 * absf(f - 1.0) - 0.035 * absf(k - 1.0), 0.18 - 0.18 * f, -0.24 + 0.24 * k), Vector3(0, -8 + 8 * k, 10 - 10 * f), "cono", [0.12, 0.11, 0.03, [16, 5, 7][(f + k) % 3]], ["hojalata", "oro", "plata"][(f + k) % 3], NULO, Vector3(0, 0, 90))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.44), NULO, "cono", [0.3, 0.12, 0.34, 12], "hojalata", Vector3(0, 0, -0.08), Vector3(-90, 0, 0), Vector3(0.62, 1, 1))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.13, -0.04), Vector3(8, 0, 0), "caja", [0.15, 0.05, 0.28], "plata_vieja", Vector3(0, 0, -0.1))
	_q(l, "ojo_*", "cabeza", Vector3(0.15, 0.08, -0.04), NULO, "esfera", [0.06], "ojo")
	_q(l, "aureola", "cabeza", Vector3(0, 0.2, 0.06), Vector3(-14, 0, 0), "toro", [0.2, 0.235], "oro", NULO, Vector3(90, 0, 0))
	for k in 5: # velas de promesa en el lomo
		_q(l, "vela_%d" % k, "cuerpo", Vector3(0, 0.38 - 0.035 * absf(k - 2.0), -0.26 + 0.13 * k), NULO, "cono", [0.035, 0.03, 0.2 - 0.03 * (k % 2), 8], "cal", Vector3(0, 0.08, 0))
		_q(l, "llama_%d" % k, "vela_%d" % k, Vector3(0, 0.2 - 0.015 * (k % 2), 0), NULO, "esfera", [0.026, 0.08], "sol")
	_q(l, "aleta_*", "cuerpo", Vector3(0.19, -0.08, -0.14), Vector3(0, 0, -32), "prisma", [0.3, 0.34, 0.025], "hojalata", Vector3(0.15, 0, 0.06), Vector3(90, 0, -90))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0, 0.44), NULO, "cono", [0.2, 0.09, 0.32, 10], "madera", Vector3(0, 0, 0.1), Vector3(90, 0, 0), Vector3(0.6, 1, 1))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.26), NULO, "prisma", [0.56, 0.36, 0.03], "oro", Vector3(0, 0, 0.12), Vector3(0, -90, 90))
	for k in 3: # las cintas de los que pidieron
		_q(l, "cinta_%d" % k, "cuerpo", Vector3(-0.08 + 0.08 * k, -0.36, -0.06 + 0.14 * k), NULO, "caja", [0.055, 0.44, 0.012], ["hilo", "azul_claro", "lienzo"][k], Vector3(0, -0.2, 0))
		_q(l, "cinta_b%d" % k, "cinta_%d" % k, Vector3(0, -0.42, 0), Vector3(12, 0, 0), "caja", [0.05, 0.3, 0.012], ["hilo", "azul_claro", "lienzo"][k], Vector3(0, -0.14, 0))
	_aro(l, "cabeza", Vector3(0, 0.46, 0), 0.12)


## Pez con forma de lágrima y otro más chico adentro, y otro adentro de ese. Cada olvido le saca una capa.
static func _lagrima(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.2, 0), Vector3(-14, 0, 0), "esfera", [0.4, 0.8], "agua")
	_q(l, "gota", "cuerpo", Vector3(0, 0.24, 0.06), Vector3(12, 0, 0), "cono", [0.33, 0.06, 0.62, 16], "agua", Vector3(0, 0.26, 0))
	_q(l, "cola_0", "gota", Vector3(0, 0.55, 0), Vector3(20, 0, 0), "cono", [0.065, 0.035, 0.3, 8], "piel_pez", Vector3(0, 0.13, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0.27, 0), Vector3(24, 0, 0), "cono", [0.036, 0.02, 0.24, 8], "piel_pez", Vector3(0, 0.1, 0))
	_q(l, "velo_*", "cola_1", Vector3(0.02, 0.2, 0), Vector3(0, 0, -34), "prisma", [0.2, 0.42, 0.018], "aleta", Vector3(0, 0.17, 0), Vector3(180, 0, 0))
	_q(l, "medio", "cuerpo", Vector3(0, -0.03, 0), NULO, "esfera", [0.27, 0.56], "piel_pez")
	_q(l, "medio_gota", "medio", Vector3(0, 0.18, 0.03), Vector3(10, 0, 0), "cono", [0.2, 0.03, 0.36, 12], "piel_pez", Vector3(0, 0.14, 0))
	_q(l, "chico", "medio", Vector3(0, -0.05, -0.24), NULO, "esfera", [0.12, 0.24], "lagrima")
	_q(l, "chico_gota", "chico", Vector3(0, 0.08, 0), NULO, "cono", [0.08, 0.01, 0.17, 10], "lagrima", Vector3(0, 0.07, 0))
	_q(l, "ojo_*", "cuerpo", Vector3(0.23, 0.1, -0.29), NULO, "esfera", [0.075], "loza")
	_q(l, "pupila_*", "ojo_*", Vector3(0.02, -0.015, -0.055), NULO, "esfera", [0.036], "pupila")
	_q(l, "bolsa_*", "ojo_*", Vector3(0, -0.07, -0.015), Vector3(0, 0, -10), "capsula", [0.025, 0.13], "aleta", NULO, Vector3(0, 0, 90))
	_q(l, "goteo_*", "bolsa_*", Vector3(0.01, -0.08, -0.01), NULO, "esfera", [0.03, 0.12], "agua_viva")
	_q(l, "labio", "cuerpo", Vector3(0, -0.12, -0.38), NULO, "toro", [0.045, 0.085], "carne", NULO, Vector3(90, 0, 0))
	_q(l, "boca", "labio", NULO, NULO, "esfera", [0.05], "pupila", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "aleta_*", "cuerpo", Vector3(0.35, -0.06, 0.02), Vector3(0, -20, -20), "prisma", [0.26, 0.42, 0.018], "aleta", Vector3(0.18, 0, 0), Vector3(90, 0, 90))
	_q(l, "aleta_b_*", "cuerpo", Vector3(0.14, -0.36, 0.06), Vector3(20, 0, 14), "prisma", [0.14, 0.3, 0.018], "aleta", Vector3(0, -0.12, 0))
	for k in 4:
		_q(l, "cresta_%d" % k, "cuerpo" if k < 2 else "gota", Vector3(0, 0.12 + 0.15 * k, 0.37 - 0.03 * k) if k < 2 else Vector3(0, 0.02 + 0.17 * (k - 1), 0.25 - 0.08 * (k - 1)), Vector3(54, 0, 0), "cono", [0.05, 0.006, 0.2 - 0.02 * k, 5], "piel_pez", Vector3(0, 0.07, 0))
	_aro(l, "cuerpo", Vector3(0, 0.6, 0.06), 0.3)


## Rastrillo salinero que siguió solo: patas de garza, los dientes por quijada y una venda, porque nunca necesitó ver.
static func _rastrillo(l: Array) -> void:
	_q(l, "lomo", "raiz", Vector3(0, 0.98, 0.1), Vector3(6, 0, 0), "cono", [0.075, 0.06, 1.3, 8], "tabla", NULO, Vector3(90, 0, 0))
	_q(l, "costal", "lomo", Vector3(0, -0.02, 0.06), NULO, "capsula", [0.2, 0.74], "lienzo", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.1))
	for k in 3:
		_q(l, "atadura_%d" % k, "costal", Vector3(0, 0, -0.2 + 0.2 * k), NULO, "toro", [0.17, 0.225], "soga", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.1))
	_q(l, "cuello", "lomo", Vector3(0, 0.0, -0.6), Vector3(28, 0, 0), "cono", [0.06, 0.05, 0.56, 8], "tabla", Vector3(0, 0, -0.24), Vector3(-90, 0, 0))
	_q(l, "cabezal", "cuello", Vector3(0, 0, -0.52), Vector3(-34, 0, 0), "caja", [1.1, 0.12, 0.14], "madera")
	_q(l, "zuncho_*", "cabezal", Vector3(0.48, 0, 0), NULO, "caja", [0.07, 0.15, 0.17], "plata_vieja")
	for k in 8:
		_q(l, "puas_%d" % k, "cabezal", Vector3(-0.49 + 0.14 * k, -0.04, 0), Vector3(12, 0, 0), "cono", [0.032, 0.006, 0.42, 6], "marfil" if k % 3 != 1 else "plata_vieja", Vector3(0, -0.2, 0), Vector3(180, 0, 0))
	_q(l, "venda", "cabezal", Vector3(0, 0.03, 0), Vector3(0, 0, 3), "caja", [0.44, 0.11, 0.17], "lienzo")
	_q(l, "nudo", "venda", Vector3(0.22, 0, 0.07), Vector3(20, 0, 20), "caja", [0.07, 0.3, 0.02], "lienzo", Vector3(0, -0.13, 0))
	_q(l, "mancha_*", "venda", Vector3(0.1, 0, -0.085), NULO, "esfera", [0.04], "lagrima", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "oreja_*", "cabezal", Vector3(0.24, 0.06, 0.03), Vector3(-20, 0, -30), "cono", [0.055, 0.008, 0.26, 6], "cuero", Vector3(0, 0.12, 0), NULO, Vector3(1, 1, 0.5))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "lomo", Vector3(0.11, -0.02, -0.3 + 0.62 * k), Vector3(-10 + 24 * k, 0, 12), 0.48, 0.05, 0.034, "madera")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.47, 0), Vector3(4 - 38 * k, 0, -10), 0.5 if k == 0 else 0.52, 0.036, 0.024, "tabla")
		_q(l, "pala_*%d" % k, "cana_*%d" % k, Vector3(0, -0.47, -0.02), Vector3(0 + 8 * k, 0, 0), "caja", [0.13, 0.035, 0.2], "plata_vieja", Vector3(0, -0.01, -0.03))
	_tramo(l, "hueso_*", "costal", Vector3(0.18, -0.06, 0.1), Vector3(0, 0, 8), 0.3, 0.03, 0.03, "hueso") # los que ya separó
	_q(l, "cola", "lomo", Vector3(0, 0, 0.62), Vector3(-30, 0, 0), "cono", [0.09, 0.02, 0.34, 8], "soga", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_aro(l, "cabezal", Vector3(0, 0.36, 0), 0.15)


## Cobrador del tributo: levita de párpados, un ojo por familia, el embudo para no perder gota y el libro para no perder nombre.
static func _recaudador(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.96, 0), NULO, "cono", [0.24, 0.2, 0.2, 12], "luto")
	_tramo(l, "muslo_*", "cadera", Vector3(0.11, -0.04, 0), NULO, 0.46, 0.1, 0.07, "luto")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.45, 0), NULO, 0.42, 0.07, 0.05, "luto")
	_q(l, "zapato_*", "pierna_*", Vector3(0, -0.42, -0.06), NULO, "caja", [0.13, 0.09, 0.32], "cuero")
	_q(l, "torso", "cadera", Vector3(0, 0.06, 0), Vector3(-6, 0, 0), "cono", [0.22, 0.32, 0.72, 14], "parpado", Vector3(0, 0.36, 0), NULO, Vector3(1, 1, 0.7))
	_q(l, "faldon_*", "cadera", Vector3(0.1, 0.02, 0.12), Vector3(-8, 0, 4), "caja", [0.24, 0.7, 0.05], "parpado", Vector3(0, -0.33, 0))
	var ojos := [[0.0, 0.56, 0.08], [-0.16, 0.42, 0.06], [0.15, 0.38, 0.065], [-0.05, 0.27, 0.055], [0.11, 0.17, 0.045], [-0.14, 0.13, 0.05]]
	for k in 6:
		var q: Array = ojos[k]
		_q(l, "ojo_%d" % k, "torso", Vector3(q[0], q[1], -0.2 + absf(q[0]) * 0.25 + (0.5 - q[1]) * 0.09), NULO, "esfera", [q[2]], "loza")
		_q(l, "iris_%d" % k, "ojo_%d" % k, Vector3(0, 0, -q[2] * 0.8), NULO, "esfera", [q[2] * 0.45], "agua_viva" if k % 2 == 0 else "ojo_rojo")
	_q(l, "cuello", "torso", Vector3(0, 0.72, 0), NULO, "cono", [0.1, 0.13, 0.16, 10], "lienzo", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, -0.02), Vector3(6, 0, 0), "capsula", [0.13, 0.42], "parpado", Vector3(0, 0.16, 0))
	_q(l, "ojo_mayor", "cabeza", Vector3(0, 0.2, -0.08), NULO, "esfera", [0.1], "loza")
	_q(l, "iris_mayor", "ojo_mayor", Vector3(0, 0, -0.075), NULO, "esfera", [0.05], "ojo")
	_q(l, "parpado", "ojo_mayor", Vector3(0, 0.055, -0.01), Vector3(-8, 0, 0), "caja", [0.24, 0.07, 0.2], "parpado")
	_q(l, "ala", "cabeza", Vector3(0, 0.33, 0), Vector3(-4, 0, 3), "cono", [0.3, 0.3, 0.035, 18], "luto")
	_q(l, "copa", "ala", Vector3(0, 0.01, 0), NULO, "cono", [0.17, 0.2, 0.42, 16], "luto", Vector3(0, 0.21, 0))
	_q(l, "cinta", "copa", Vector3(0, 0.05, 0), NULO, "cono", [0.18, 0.182, 0.07, 16], "plata")
	_q(l, "hombro_*", "torso", Vector3(0.32, 0.6, 0), NULO, "esfera", [0.11], "parpado")
	_tramo(l, "brazo_*", "hombro_*", Vector3(0.03, -0.03, 0), Vector3(14, 0, 8), 0.42, 0.075, 0.06, "parpado")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.4, 0), Vector3(54, 0, -10), 0.4, 0.06, 0.045, "luto")
	_q(l, "embudo", "antebrazo_d", Vector3(0, -0.44, 0), Vector3(-50, 0, 0), "cono", [0.03, 0.2, 0.26, 14], "hojalata", Vector3(0, 0.05, 0))
	_tramo(l, "cano", "embudo", Vector3(0, -0.06, 0), NULO, 0.22, 0.032, 0.02, "hojalata")
	_q(l, "libro", "antebrazo_i", Vector3(0, -0.43, 0), Vector3(-60, 0, 0), "caja", [0.32, 0.05, 0.24], "cuero")
	_q(l, "hojas", "libro", Vector3(0, 0.035, 0), NULO, "caja", [0.28, 0.035, 0.21], "lienzo")
	for k in 3: # frascos con la recaudación del día
		_q(l, "frasco_%d" % k, "cadera", Vector3(-0.13 + 0.13 * k, 0.0, -0.22), NULO, "cono", [0.04, 0.035, 0.13, 8], "lagrima")
	_aro(l, "copa", Vector3(0, 0.54, 0), 0.16)


## Salamanquesa con el lomo de azulejos. Se pega a la loza fría hasta que la loza queda blanca y ella más azul.
static func _salamanquesa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.36, 0), NULO, "esfera", [0.27, 0.36], "piel_azul", NULO, NULO, Vector3(0.95, 1, 1.75))
	_q(l, "panza", "cuerpo", Vector3(0, -0.06, 0), NULO, "esfera", [0.24, 0.28], "panza", NULO, NULO, Vector3(0.9, 1, 1.7))
	for f in 4: # los azulejos robados, cada uno de otra casa
		for c in 2:
			_q(l, "azulejo_%d%d" % [f, c], "cuerpo", Vector3(-0.085 + 0.17 * c, 0.155 - 0.02 * absf(f - 1.5), -0.27 + 0.18 * f), Vector3(-6 + 4 * f, 0, 16 - 32 * c), "caja", [0.16, 0.045, 0.165], ["loza", "azul", "azul_claro"][(f + c) % 3])
	_q(l, "cuello", "cuerpo", Vector3(0, 0.03, -0.42), Vector3(10, 0, 0), "capsula", [0.16, 0.36], "piel_azul", Vector3(0, 0, -0.06), Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.03, -0.24), Vector3(-10, 0, 0), "esfera", [0.19, 0.24], "piel_azul", Vector3(0, 0, -0.06), NULO, Vector3(1.1, 1, 1.35))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, 0.0), NULO, "esfera", [0.17, 0.12], "panza", Vector3(0, 0, -0.08), NULO, Vector3(1.05, 1, 1.35))
	_q(l, "lengua", "mandibula", Vector3(0, 0.04, -0.24), NULO, "capsula", [0.03, 0.18], "carne", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.07, -0.1), NULO, "esfera", [0.075], "sol")
	_q(l, "pupila_*", "ojo_*", Vector3(0.045, 0.005, -0.035), Vector3(0, -50, 0), "caja", [0.02, 0.11, 0.05], "pupila")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.02, -0.28 + 0.56 * k), Vector3(0, 26 - 52 * k, 70), 0.3, 0.075, 0.055, "piel_azul")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.29, 0), Vector3(0, 0, -58), 0.24, 0.055, 0.045, "piel_azul")
		_q(l, "mano_*%d" % k, "cana_*%d" % k, Vector3(0, -0.23, 0), Vector3(0, 0, -12), "cono", [0.1, 0.07, 0.04, 10], "azul_claro")
		for d in 3:
			_q(l, "dedo_*%d%d" % [k, d], "mano_*%d" % k, Vector3(0, 0, -0.04), Vector3(0, -46 + 46 * d, 0), "esfera", [0.045, 0.05], "azul", Vector3(0, -0.005, -0.09), NULO, Vector3(0.9, 1, 1.5))
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0, 0.42) if k == 0 else Vector3(0, 0, 0.21), Vector3(2 if k < 2 else -16, 12, 0), "capsula", [0.125 - 0.02 * k, 0.32], "piel_azul" if k % 2 == 0 else "azul_claro", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.26, 0), 0.13)


## Sifón de pozo con una boca en cada punta: camina doblándose, apoyado en las dos, y lo que traga de un lado sale arena del otro.
static func _sifon(l: Array) -> void:
	_q(l, "lomo", "raiz", Vector3(0, 1.09, 0), NULO, "capsula", [0.23, 0.6], "verdin", NULO, Vector3(90, 0, 0))
	_q(l, "brida", "lomo", NULO, NULO, "toro", [0.19, 0.31], "bronce", NULO, Vector3(90, 0, 0))
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "perno_%d" % k, "brida", Vector3(cos(a) * 0.27, sin(a) * 0.27, 0), NULO, "esfera", [0.042], "plata_vieja")
	_q(l, "vastago", "lomo", Vector3(0, 0.2, 0), NULO, "cono", [0.045, 0.045, 0.24, 8], "bronce", Vector3(0, 0.1, 0))
	_q(l, "volante", "vastago", Vector3(0, 0.23, 0), NULO, "toro", [0.15, 0.2], "lacre")
	for k in 2:
		_q(l, "radio_%d" % k, "volante", NULO, Vector3(0, 90 * k, 0), "caja", [0.35, 0.03, 0.04], "lacre")
	for lado: String in ["a", "b"]: # adelante chupa, atrás devuelve
		var s := -1.0 if lado == "a" else 1.0
		var padre := "lomo"
		for k in 4:
			var n := "tubo_%s%d" % [lado, k]
			_tramo(l, n, padre, Vector3(0, -0.02, 0.24 * s) if k == 0 else Vector3(0, -0.27, 0), Vector3(([-62.0, 26.0, 26.0, 10.0][k]) * s, 0, 0), 0.31, 0.21 - 0.005 * k, 0.2 - 0.005 * k, "verdin" if k % 2 == 0 else "musgo")
			_q(l, "aro_%s%d" % [lado, k], n, Vector3(0, -0.27, 0), NULO, "toro", [0.16, 0.235], "bronce")
			padre = n
		_q(l, "boca_" + lado, padre, Vector3(0, -0.28, 0), NULO, "cono", [0.32, 0.2, 0.16, 16], "bronce", Vector3(0, -0.06, 0))
		_q(l, "labio_" + lado, "boca_" + lado, Vector3(0, -0.13, 0), NULO, "toro", [0.24, 0.34], "carne")
	_q(l, "agua", "boca_a", Vector3(0, -0.11, 0), NULO, "cono", [0.25, 0.25, 0.04, 14], "agua_viva")
	_q(l, "arena", "boca_b", Vector3(0, -0.12, 0), NULO, "cono", [0.27, 0.2, 0.07, 12], "costra")
	_q(l, "manometro", "tubo_a0", Vector3(0, -0.12, -0.22), Vector3(0, 0, 0), "cono", [0.15, 0.15, 0.06, 18], "loza", NULO, Vector3(90, 0, 0))
	_q(l, "bisel", "manometro", Vector3(0, 0, -0.02), NULO, "toro", [0.13, 0.17], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "aguja", "manometro", Vector3(0, 0, -0.04), Vector3(0, 0, 40), "caja", [0.02, 0.13, 0.015], "ojo_rojo", Vector3(0, 0.05, 0))
	_q(l, "ojo_*", "manometro", Vector3(0.18, 0.06, 0.0), NULO, "esfera", [0.05], "ojo")
	_aro(l, "volante", Vector3(0, 0.18, 0), 0.17)


# --- Animaciones ---

## [segundos, [[articulación, giro (o "p", metros / "e", escala), fase, vueltas]]]
static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"alfiler_rojo": # paso de garza en puntas de pie; la hebra siempre llega un poco después
			var hila := func(a: float) -> Array:
				return [["hebra_0", Vector3(a, 0, a), 0.2, 1], ["hebra_1", Vector3(a * 1.4, 0, a), 0.4, 1], ["carrete", Vector3(0, a * 3.0, 0), 0.0, 1]]
			return {
				"idle": [2.6, hila.call(6.0) + [["antebrazo_d", Vector3(12, 0, 8), 0.0, 2], ["bastidor", Vector3(0, 14, 0), 0.0, 1], ["cabeza", Vector3(8, 18, 0), 0.3, 1], ["torso", Vector3(2, 0, 2), 0.0, 1]]],
				"walk": [1.1, hila.call(12.0) + _bipedo(28, 22) + [["torso", Vector3(3, 6, 3), 0.0, 1], ["cadera", "p", Vector3(0, -0.09, 0), 0.0, 1], ["cabeza", Vector3(-4, -6, 0), 0.0, 1]]],
				"run": [0.52, hila.call(24.0) + _bipedo(44, 34) + [["torso", Vector3(-10, 0, 5), 0.0, 1], ["cadera", "p", Vector3(0, -0.2, 0), 0.0, 1], ["brazo_i", Vector3(-26, 0, -20), 0.0, 1]]],
			}
		&"basilica_coral": # procesión: tres patas de un lado, tres del otro, y el badajo marca el paso
			return {
				"idle": [4.2, [["badajo", Vector3(8, 0, 10), 0.0, 1], ["nave", Vector3(1, 0, 0.6), 0.0, 1], ["fiel_0", Vector3(-22, 0, 0), 0.0, 2], ["fiel_1", Vector3(-22, 0, 0), 0.2, 2], ["fiel_2", Vector3(-22, 0, 0), 0.4, 2], ["ojo", "e", 0.2, 0.0, 1]]],
				"walk": [2.0, _pasos(3, Vector3(16, 0, 7)) + [["nave", Vector3(1, 0, 3), 0.0, 1], ["nave", "p", Vector3(0, 0.05, 0), 0.0, 2], ["badajo", Vector3(0, 0, 26), 0.1, 1]]],
				"run": [1.2, _pasos(3, Vector3(25, 0, 9)) + [["nave", Vector3(3, 0, 4), 0.0, 1], ["nave", "p", Vector3(0, 0.09, 0), 0.0, 2], ["badajo", Vector3(24, 0, 40), 0.1, 1], ["aguja_i", Vector3(0, 0, 4), 0.0, 2], ["aguja_d", Vector3(0, 0, -4), 0.0, 2]]],
			}
		&"bogavante_reloj": # la aguja grande da un salto por paso; la chica, uno por vuelta
			var hora := func(v: int) -> Array:
				return [["aguja_grande", Vector3(0, 0, 44), 0.0, v], ["aguja_chica", Vector3(0, 0, 14), 0.0, 1], ["antena_i", Vector3(14, 0, 12), 0.0, v], ["antena_d", Vector3(14, 0, -12), 0.4, v]]
			return {
				"idle": [3.0, hora.call(2) + _onda("cola_%d", 4, Vector3(4, 0, 0), 0.1) + [["maza", Vector3(0, 8, 0), 0.0, 1], ["dedo", Vector3(0, 14, 0), 0.2, 1], ["minutero", Vector3(10, 0, 0), 0.0, 3]]],
				"walk": [1.1, hora.call(2) + _pasos(3, Vector3(0, 20, 9)) + _onda("cola_%d", 4, Vector3(6, 0, 0), 0.12) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["brazo_d", Vector3(0, 10, 0), 0.0, 1]]],
				"run": [0.5, hora.call(1) + _pasos(3, Vector3(0, 32, 14)) + _onda("cola_%d", 4, Vector3(16, 0, 0), 0.06) + [["cuerpo", "p", Vector3(0, 0.05, 0.05), 0.0, 1], ["brazo_d", Vector3(12, 0, 0), 0.0, 1]]],
			}
		&"cantaro_mudo": # se hamaca para no derramar; igual derrama
			var rebalsa := func(a: float) -> Array:
				return [["panza", Vector3(2, a * 0.5, a), 0.0, 1], ["tapon", "p", Vector3(0, 0.02, 0), 0.0, 3], ["brazo_i", Vector3(a * 1.6, 0, 0), 0.5, 1], ["brazo_d", Vector3(a * 1.6, 0, 0), 0.0, 1], ["chorro", "e", 0.5, 0.0, 2], ["charco", "e", 0.16, 0.2, 2]]
			return {
				"idle": [3.2, rebalsa.call(2.0) + [["grieta", "e", 0.12, 0.0, 1], ["antebrazo_i", Vector3(6, 0, 0), 0.2, 1]]],
				"walk": [1.4, rebalsa.call(8.0) + [["muslo_i", Vector3(26, 0, 0), 0.0, 1], ["muslo_d", Vector3(26, 0, 0), 0.5, 1], ["panza", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
				"run": [0.8, rebalsa.call(13.0) + [["muslo_i", Vector3(40, 0, 0), 0.0, 1], ["muslo_d", Vector3(40, 0, 0), 0.5, 1], ["panza", Vector3(-8, 0, 0), 0.0, 2], ["panza", "p", Vector3(0, 0.1, 0), 0.0, 2]]],
			}
		&"caracola_tono": # el pie se estira, la espira espera y después lo alcanza
			var sopla := func(a: float, v: int) -> Array:
				return [["nota", "e", a, 0.0, v], ["labio", "e", a * 0.2, 0.1, v], ["plato_0", Vector3(0, 0, a * 14.0), 0.0, 3], ["plato_1", Vector3(0, 0, a * 14.0), 0.2, 3], ["tallo_i", Vector3(10, 0, 8), 0.0, 1], ["tallo_d", Vector3(10, 0, 8), 0.4, 1]]
			return {
				"idle": [3.4, sopla.call(0.5, 1) + _onda("vuelta_%d", 5, Vector3(0, 5, 1.5), 0.12)],
				"walk": [1.6, sopla.call(0.4, 1) + [["pie", "e", 0.12, 0.0, 1], ["cola", Vector3(0, 16, 0), 0.0, 1], ["concha", Vector3(6, 0, 3), 0.3, 1]] + _onda("vuelta_%d", 5, Vector3(3, 0, 0), 0.1)],
				"run": [0.85, sopla.call(0.7, 2) + [["pie", "e", 0.2, 0.0, 1], ["pie", "p", Vector3(0, 0.02, 0.1), 0.0, 1], ["cola", Vector3(0, 28, 0), 0.0, 1], ["concha", Vector3(12, 0, 4), 0.3, 1]] + _onda("vuelta_%d", 5, Vector3(6, 0, 0), 0.08)],
			}
		&"ermitanio_dedal": # camina ladeado para que la luz le pegue en las piedras
			var brilla := [["gema_0", "e", 0.25, 0.0, 1], ["gema_1", "e", 0.25, 0.33, 1], ["gema_2", "e", 0.25, 0.66, 1], ["hebra", Vector3(14, 18, 0), 0.2, 1]]
			return {
				"idle": [2.4, brilla + [["dedal", Vector3(3, 8, 0), 0.0, 1], ["dedo_a", Vector3(0, -16, 0), 0.0, 3], ["dedo_b", Vector3(0, 16, 0), 0.0, 3], ["tallo_i", Vector3(12, 0, 0), 0.0, 2], ["tallo_d", Vector3(12, 0, 0), 0.5, 2]]],
				"walk": [0.8, brilla + _pasos(3, Vector3(0, 24, 10)) + [["cuerpo", Vector3(0, 14, 0), 0.0, 1], ["dedal", Vector3(6, 0, 7), 0.0, 1], ["cuerpo", "p", Vector3(0.03, 0.02, 0), 0.0, 2]]],
				"run": [0.4, brilla + _pasos(3, Vector3(0, 36, 16)) + [["dedal", Vector3(12, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["brazo_d", Vector3(0, 16, 0), 0.0, 1], ["antena_i", Vector3(20, 0, 0), 0.0, 2], ["antena_d", Vector3(20, 0, 0), 0.3, 2]]],
			}
		&"esponja_fiebre": # respira por el lomo: se hincha entera antes de cada paso
			var jadea := func(a: float, v: int) -> Array:
				return [["cuerpo", "e", a, 0.0, v], ["tubo_0", "e", a * 2.0, 0.2, v], ["tubo_1", "e", a * 2.0, 0.35, v], ["tubo_2", "e", a * 2.0, 0.5, v], ["mercurio", "e", 0.4, 0.0, 1], ["punta_0", Vector3(10, 0, 8), 0.2, 1]]
			return {
				"idle": [2.2, jadea.call(0.05, 1) + [["cuerpo", Vector3(1, 0, 0.7), 0.0, 5], ["parpado_i", Vector3(12, 0, 0), 0.0, 1], ["parpado_d", Vector3(12, 0, 0), 0.0, 1]]],
				"walk": [1.5, jadea.call(0.04, 1) + _pasos(2, Vector3(24, 0, 0)) + [["cuerpo", Vector3(0, 6, 5), 0.0, 1], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(20, 0, 0), 0.0, 1]]],
				"run": [0.85, jadea.call(0.07, 2) + _pasos(2, Vector3(36, 0, 0)) + [["cuerpo", Vector3(-6, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["brazo_i", Vector3(46, 0, -30), 0.0, 2], ["brazo_d", Vector3(46, 0, -30), 0.5, 2]]],
			}
		&"estrella_manca": # se bambolea como quien aprendió ayer; la mano le va contando los pasos
			var cuenta := [["dedo_0", Vector3(34, 0, 0), 0.0, 1], ["dedo_1", Vector3(34, 0, 0), 0.2, 1], ["dedo_2", Vector3(34, 0, 0), 0.4, 1], ["dedo_3", Vector3(34, 0, 0), 0.6, 1]]
			return {
				"idle": [2.8, cuenta + [["muneca", Vector3(0, 24, 10), 0.0, 1], ["cima", Vector3(6, 0, 9), 0.0, 1], ["punta", Vector3(14, 0, 10), 0.2, 1], ["codo_i", Vector3(0, 0, 16), 0.0, 1], ["boton", Vector3(0, 0, 12), 0.0, 1]]],
				"walk": [1.2, cuenta + _bipedo(28, 14) + [["centro", Vector3(0, 12, 11), 0.0, 1], ["centro", "p", Vector3(0.05, 0.05, 0), 0.0, 2], ["cima", Vector3(0, 0, -14), 0.1, 1], ["brazo_i", Vector3(20, 0, 14), 0.5, 1]]],
				"run": [0.64, _bipedo(44, 26) + [["centro", Vector3(-8, 18, 15), 0.0, 1], ["centro", "p", Vector3(0, -0.14, 0), 0.0, 1], ["cima", Vector3(-14, 0, -18), 0.1, 1], ["munon", Vector3(38, 0, 0), 0.0, 1], ["brazo_i", Vector3(38, 0, 0), 0.5, 1]]],
			}
		&"garrafa_perlas": # pasitos cortos: adentro el llanto hace ola y le corrige el rumbo
			var ola := func(a: float) -> Array:
				return [["llanto", Vector3(a, 0, -a), 0.2, 1], ["lagrima_0", "p", Vector3(0.03, 0.06, 0.03), 0.0, 1], ["lagrima_1", "p", Vector3(0.03, 0.06, 0.03), 0.3, 1], ["lagrima_2", "p", Vector3(0.03, 0.06, 0.03), 0.6, 1]] + _onda("hilo_i%d", 5, Vector3(a * 0.6, 0, a * 0.5), 0.12) + _onda("hilo_d%d", 5, Vector3(a * 0.6, 0, -a * 0.5), 0.12)
			return {
				"idle": [2.8, ola.call(8.0) + [["cuello", Vector3(3, 12, 0), 0.0, 1], ["corcho", "p", Vector3(0, 0.015, 0), 0.0, 4]]],
				"walk": [0.9, ola.call(15.0) + [["muslo_i", Vector3(30, 0, 0), 0.0, 1], ["muslo_d", Vector3(30, 0, 0), 0.5, 1], ["cesto", Vector3(0, 6, 8), 0.0, 1], ["cuello", Vector3(0, 0, -6), 0.1, 1]]],
				"run": [0.46, ola.call(24.0) + [["muslo_i", Vector3(46, 0, 0), 0.0, 1], ["muslo_d", Vector3(46, 0, 0), 0.5, 1], ["cesto", Vector3(-7, 0, 9), 0.0, 1], ["cesto", "p", Vector3(0, 0.08, 0), 0.0, 2]]],
			}
		&"madre_salmuera": # no camina: la trae una marea chiquita, y acuna todo el tiempo
			var acuna := func(a: float, v: int) -> Array:
				return [["cuna", Vector3(0, 0, a), 0.0, v], ["cuna", "p", Vector3(0.05, 0.02, 0), 0.0, v], ["antebrazo_i", Vector3(0, 0, a * 0.5), 0.0, v], ["antebrazo_d", Vector3(0, 0, -a * 0.5), 0.0, v], ["velo_0", Vector3(a * 0.6, 0, 3), 0.2, 1], ["velo_1", Vector3(a, 0, 4), 0.35, 1], ["espuma", "e", 0.06, 0.0, 2], ["agua", "e", 0.08, 0.3, 1]]
			return {
				"idle": [3.6, acuna.call(9.0, 1) + [["cabeza", Vector3(-6, 0, 7), 0.0, 1], ["surco_i", "e", 0.3, 0.0, 1], ["surco_d", "e", 0.3, 0.5, 1]]],
				"walk": [2.0, acuna.call(14.0, 1) + [["falda", Vector3(1.5, 0, 2), 0.0, 1], ["torso", Vector3(-3, 0, -5), 0.1, 1]]],
				"run": [1.1, acuna.call(20.0, 1) + [["falda", Vector3(-3, 0, 2.5), 0.0, 1], ["falda", "p", Vector3(0, 0.03, 0), 0.0, 2], ["torso", Vector3(-6, 0, -6), 0.1, 1], ["cabeza", Vector3(12, 0, 0), 0.0, 1]]],
			}
		&"manta_de_cal": # aletea por tramos y arrastra la brocha
			var aletea := func(a: float, v: int) -> Array:
				return [["ala_i", Vector3(0, 0, a), 0.0, v], ["ala_d", Vector3(0, 0, -a), 0.0, v], ["ala_b_i", Vector3(0, 0, a), 0.14, v], ["ala_b_d", Vector3(0, 0, -a), 0.14, v], ["ala_c_i", Vector3(0, 0, a * 1.2), 0.28, v], ["ala_c_d", Vector3(0, 0, -a * 1.2), 0.28, v]]
			return {
				"idle": [2.8, aletea.call(13.0, 1) + _onda("cola_%d", 5, Vector3(3, 8, 0), 0.12) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1]]],
				"walk": [1.9, aletea.call(20.0, 1) + _onda("cola_%d", 5, Vector3(4, 10, 0), 0.1) + [["cuerpo", "p", Vector3(0, 0.14, 0), 0.2, 1], ["cuerpo", Vector3(3, 0, 6), 0.0, 1]]],
				"run": [1.0, aletea.call(30.0, 1) + _onda("cola_%d", 5, Vector3(8, 5, 0), 0.08) + [["cuerpo", "p", Vector3(0, 0.16, 0), 0.2, 1], ["cuerpo", Vector3(-9, 0, 4), 0.0, 1], ["cuerno_i", Vector3(0, 16, 0), 0.0, 2], ["cuerno_d", Vector3(0, -16, 0), 0.0, 2]]],
			}
		&"noria_sedienta": # la rueda empuja media vuelta y los pilares la siguen
			var gira := func(a: float) -> Array:
				return [["rueda", Vector3(a, 0, 0), 0.0, 1], ["soga_0", Vector3(12, 0, 7), 0.2, 1], ["soga_1", Vector3(16, 0, 7), 0.35, 1], ["balde", Vector3(12, 0, 0), 0.5, 1]]
			return {
				"idle": [4.0, gira.call(12.0) + [["dintel", Vector3(0, 0, 1.5), 0.0, 2], ["ojo", "e", 0.2, 0.0, 1]]],
				"walk": [1.8, gira.call(44.0) + _bipedo(18, 12) + [["eje", Vector3(0, 5, 4), 0.0, 1], ["eje", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
				"run": [1.05, gira.call(88.0) + _bipedo(28, 20) + [["eje", Vector3(-5, 0, 6), 0.0, 1], ["eje", "p", Vector3(0, 0.08, 0), 0.0, 2]]],
			}
		&"ostra_huerfana": # avanza a los aplausos
			return {
				"idle": [3.0, [["tapa", Vector3(9, 0, 0), 0.0, 1], ["grano", "e", 0.15, 0.0, 1], ["brillo", "e", 0.5, 0.0, 2], ["manto_i", Vector3(0, 6, 8), 0.0, 2], ["manto_d", Vector3(0, 6, 8), 0.3, 2], ["alga", Vector3(12, 0, 14), 0.0, 1]]],
				"walk": [0.9, [["tapa", Vector3(22, 0, 0), 0.0, 1], ["valva", "p", Vector3(0, 0.1, 0.08), 0.2, 1], ["valva", Vector3(6, 0, 0), 0.2, 1], ["pie", "e", 0.25, 0.0, 1], ["alga", Vector3(24, 0, 0), 0.2, 1]]],
				"run": [0.5, [["tapa", Vector3(27, 0, 0), 0.0, 1], ["raiz", "p", Vector3(0, 0.22, 0), 0.0, 1], ["valva", Vector3(12, 0, 0), 0.25, 1], ["alga", Vector3(40, 0, 0), 0.2, 1]]],
			}
		&"pepino_marfil": # una ola de patitas de atrás para adelante
			var ola := func(a: float, alto: float) -> Array:
				var o := [["torso", Vector3(a * 0.3, a * 0.3, 0), 0.0, 1], ["cola", Vector3(-a * 0.3, a * 0.3, 0), 0.4, 1], ["cola_b", Vector3(0, a * 0.5, 0), 0.6, 1], ["cuerpo", "p", Vector3(0, alto, 0), 0.0, 2]]
				for k in 4:
					o.append(["pata_i%d" % k, Vector3(a, 0, 0), k * 0.22, 1])
					o.append(["pata_d%d" % k, Vector3(a, 0, 0), k * 0.22 + 0.5, 1])
				return o
			var mastica := [["boca", "e", 0.14, 0.0, 2], ["ramita_0", Vector3(16, 0, 0), 0.0, 2], ["ramita_1", Vector3(0, 16, 0), 0.2, 2], ["ramita_2", Vector3(-16, 0, 0), 0.4, 2], ["ramita_3", Vector3(0, -16, 0), 0.6, 2]]
			return {
				"idle": [2.6, mastica + [["torso", Vector3(5, 9, 0), 0.0, 1], ["cola_b", Vector3(0, 14, 0), 0.3, 1], ["cuerpo", "e", 0.03, 0.0, 1]]],
				"walk": [1.2, mastica + ola.call(24.0, 0.02)],
				"run": [0.6, mastica + ola.call(38.0, 0.05)],
			}
		&"pez_exvoto": # nada de costado a costado y no apaga nunca una vela
			var velas := []
			for k in 5:
				velas.append(["llama_%d" % k, "e", 0.6, k * 0.21, 3])
				if k < 3:
					velas.append(["cinta_%d" % k, Vector3(12, 0, 9), k * 0.15, 1])
					velas.append(["cinta_b%d" % k, Vector3(16, 0, 9), k * 0.15 + 0.2, 1])
			return {
				"idle": [3.0, velas + [["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 1], ["cola_0", Vector3(0, 12, 0), 0.0, 1], ["cola_1", Vector3(0, 16, 0), 0.2, 1], ["mandibula", Vector3(-9, 0, 0), 0.0, 2]]],
				"walk": [1.5, velas + [["cuerpo", Vector3(0, 9, 3), 0.0, 1], ["cuerpo", "p", Vector3(0.05, 0.07, 0), 0.0, 1], ["cola_0", Vector3(0, 22, 0), 0.3, 1], ["cola_1", Vector3(0, 26, 0), 0.5, 1], ["aleta_i", Vector3(0, 0, 18), 0.0, 1], ["aleta_d", Vector3(0, 0, 18), 0.5, 1]]],
				"run": [0.72, velas + [["cuerpo", Vector3(-6, 13, 0), 0.0, 1], ["cola_0", Vector3(0, 32, 0), 0.3, 1], ["cola_1", Vector3(0, 36, 0), 0.5, 1], ["aureola", Vector3(12, 0, 0), 0.0, 2]]],
			}
		&"pez_lagrima": # sube y baja como algo que está por caer; el de adentro nada para el otro lado
			var tiembla := func(a: float, v: int) -> Array:
				return [["medio", Vector3(0, -a * 1.4, 0), 0.0, 1], ["chico", "p", Vector3(0.03, 0.03, 0), 0.0, 2], ["cola_0", Vector3(0, 0, a), 0.1, v], ["cola_1", Vector3(0, 0, a * 1.5), 0.3, v], ["goteo_i", "p", Vector3(0, -0.12, 0), 0.0, 1], ["goteo_d", "p", Vector3(0, -0.12, 0), 0.5, 1], ["aleta_i", Vector3(0, 0, a * 1.4), 0.0, v], ["aleta_d", Vector3(0, 0, a * 1.4), 0.0, v]]
			return {
				"idle": [2.4, tiembla.call(11.0, 1) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuerpo", "e", 0.04, 0.2, 2]]],
				"walk": [1.5, tiembla.call(18.0, 2) + [["cuerpo", "p", Vector3(0.06, 0.14, 0), 0.0, 1], ["cuerpo", Vector3(-8, 0, 7), 0.0, 1]]],
				"run": [0.8, tiembla.call(26.0, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuerpo", Vector3(-16, 0, 8), 0.0, 1], ["gota", Vector3(14, 0, 0), 0.2, 1]]],
			}
		&"rastrillo_ciego": # tantea con las púas antes de apoyar cada pata
			var tantea := func(a: float, v: int) -> Array:
				return [["cuello", Vector3(a * 0.3, a, 0), 0.0, 1], ["cabezal", Vector3(a * 0.7, 0, a * 0.3), 0.1, v], ["oreja_i", Vector3(18, 0, 10), 0.0, 3], ["oreja_d", Vector3(18, 0, 10), 0.4, 3], ["nudo", Vector3(14, 0, 8), 0.2, 1], ["cola", Vector3(0, 22, 0), 0.0, 1]]
			return {
				"idle": [2.8, tantea.call(16.0, 2) + [["lomo", Vector3(1, 0, 1), 0.0, 1], ["pata_d0", Vector3(9, 0, 0), 0.0, 1]]],
				"walk": [1.3, tantea.call(11.0, 2) + _pasos(2, Vector3(24, 0, 0)) + [["cana_i0", Vector3(-18, 0, 0), 0.25, 1], ["cana_d0", Vector3(-18, 0, 0), 0.75, 1], ["lomo", Vector3(0, 0, 3), 0.0, 1]]],
				"run": [0.6, tantea.call(7.0, 1) + _pasos(2, Vector3(40, 0, 0)) + [["cana_i0", Vector3(-28, 0, 0), 0.25, 1], ["cana_d0", Vector3(-28, 0, 0), 0.75, 1], ["lomo", Vector3(3, 0, 0), 0.0, 1], ["lomo", "p", Vector3(0, -0.06, 0), 0.0, 1], ["hueso_i", Vector3(34, 0, 0), 0.0, 2], ["hueso_d", Vector3(34, 0, 0), 0.5, 2]]],
			}
		&"recaudador_lagrimas": # parpadea de a uno: nunca tiene todos los ojos cerrados
			var mira := []
			for k in 6:
				mira.append(["iris_%d" % k, "p", Vector3(0.012, 0, 0), k * 0.17, 1])
				mira.append(["ojo_%d" % k, "e", 0.12, k * 0.17, 1])
			return {
				"idle": [3.4, mira + [["parpado", Vector3(26, 0, 0), 0.0, 3], ["antebrazo_i", Vector3(8, 0, 0), 0.0, 1], ["libro", Vector3(6, 0, 0), 0.2, 1], ["cabeza", Vector3(3, 20, 0), 0.0, 1], ["cano", Vector3(10, 0, 0), 0.0, 1]]],
				"walk": [1.35, mira + _bipedo(24, 18) + [["torso", Vector3(2, 6, 3), 0.0, 1], ["faldon_i", Vector3(-14, 0, 0), 0.2, 1], ["faldon_d", Vector3(-14, 0, 0), 0.7, 1], ["cadera", "p", Vector3(0, 0.04, 0), 0.0, 2], ["embudo", Vector3(0, 0, 12), 0.0, 1]]],
				"run": [0.72, mira + _bipedo(42, 34) + [["torso", Vector3(-8, 9, 0), 0.0, 1], ["faldon_i", Vector3(-34, 0, 0), 0.2, 2], ["faldon_d", Vector3(-34, 0, 0), 0.4, 2], ["cadera", "p", Vector3(0, -0.1, 0), 0.0, 1], ["ala", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
			}
		&"salamanquesa_azul": # repta en ese: despega los dedos de a uno
			var ese := func(a: float) -> Array:
				return _onda("cola_%d", 5, Vector3(0, a, 0), 0.13) + [["cuerpo", Vector3(0, a * 0.7, 0), 0.0, 1], ["cuello", Vector3(0, -a, 0), 0.05, 1]]
			return {
				"idle": [2.6, _onda("cola_%d", 5, Vector3(0, 9, 0), 0.13) + [["cabeza", Vector3(8, 22, 0), 0.0, 1], ["lengua", "p", Vector3(0, 0, 0.09), 0.0, 3], ["panza", "e", 0.07, 0.0, 4], ["mano_d0", Vector3(-16, 0, 0), 0.0, 1]]],
				"walk": [0.95, ese.call(12.0) + _pasos(2, Vector3(0, 30, 10))],
				"run": [0.4, ese.call(18.0) + _pasos(2, Vector3(0, 44, 14)) + [["cabeza", Vector3(8, 0, 0), 0.0, 1]]],
			}
		&"sifon_vivo": # paso de oruga: levanta una boca, la lleva, apoya, y recién entonces levanta la otra
			var dobla := func(a: float, alto: float) -> Array:
				return [["tubo_a0", Vector3(a, 0, 0), 0.0, 1], ["tubo_a1", Vector3(a * 0.7, 0, 0), 0.1, 1], ["tubo_b0", Vector3(a, 0, 0), 0.5, 1], ["tubo_b1", Vector3(a * 0.7, 0, 0), 0.6, 1], ["raiz", "p", Vector3(0, alto, 0), 0.0, 1], ["volante", Vector3(0, a * 4.0, 0), 0.0, 1], ["aguja", Vector3(0, 0, a * 2.0), 0.0, 2]]
			return {
				"idle": [3.0, [["tubo_a0", Vector3(5, 0, 0), 0.0, 1], ["tubo_b0", Vector3(5, 0, 0), 0.5, 1], ["raiz", "p", Vector3(0, 0.05, 0), 0.0, 1], ["lomo", "e", 0.05, 0.3, 1], ["aguja", Vector3(0, 0, 30), 0.0, 3], ["labio_a", "e", 0.1, 0.0, 2], ["volante", Vector3(0, 18, 0), 0.0, 1]]],
				"walk": [1.5, dobla.call(13.0, 0.15)],
				"run": [0.8, dobla.call(20.0, 0.22)],
			}
	return {}


## La pose `base` con algo más encima.
static func _con(base: Dictionary, mas: Dictionary) -> Dictionary:
	var d := base.duplicate()
	d.merge(mas)
	return d


## attack_a es el golpe de cerca y attack_b el grande: la clave del impacto cae donde termina la antelación de la ficha.
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"alfiler_rojo": # entra, sale y vuelve a entrar / clava la espina en el piso y tira del hilo
			var saca := {"torso": Vector3(8, -22, 0), "brazo_d": Vector3(-30, 0, 0), "antebrazo_d": Vector3(40, 0, 0)}
			var mete := {"torso": Vector3(-20, 16, 0), "brazo_d": Vector3(56, 0, 0), "antebrazo_d": Vector3(-26, 0, 0), "p:cadera": Vector3(0, -0.03, -0.2), "muslo_i": Vector3(26, 0, 0), "muslo_d": Vector3(-20, 0, 0)}
			o["attack_a"] = [1.8, [[0.0, {}], [0.34, saca], [0.5, mete], [0.68, saca], [0.85, mete], [1.03, saca], [1.2, mete], [1.8, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.75, {"torso": Vector3(18, 0, 0), "brazo_d": Vector3(130, 0, 0), "antebrazo_d": Vector3(10, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [1.0, {"torso": Vector3(-46, 0, 0), "brazo_d": Vector3(40, 0, 0), "antebrazo_d": Vector3(-40, 0, 0), "cabeza": Vector3(30, 0, 0)}],
				[1.6, {"torso": Vector3(10, 30, 0), "brazo_d": Vector3(20, 0, 30), "carrete": Vector3(0, 120, 0)}], [2.2, {"torso": Vector3(14, -30, 0), "brazo_d": Vector3(20, 0, -10), "carrete": Vector3(0, 240, 0)}], [3.0, {"carrete": Vector3(0, 359, 0)}]]]
		&"basilica_coral": # el badajo sale por la puerta / se arrodilla y levanta la bóveda
			hit = "nave"
			o["attack_a"] = [2.3, [[0.0, {}], [0.65, {"nave": Vector3(8, 0, 0), "badajo": Vector3(-46, 0, 0)}], [0.9, {"nave": Vector3(-7, 0, 0), "badajo": Vector3(84, 0, 0), "p:badajo": Vector3(0, 0, -0.3), "e:campana": Vector3(1.4, 1.4, 1.4)}], [1.4, {"badajo": Vector3(-34, 0, 0), "e:roseton": Vector3(1.2, 1.2, 1.2)}], [2.3, {}]]]
			var hinca := {"p:nave": Vector3(0, -0.12, 0), "nave": Vector3(-6, 0, 0), "e:ojo": Vector3(1.5, 1.5, 1.5)}
			for c: String in ["i", "d"]:
				for k in 3:
					hinca["pata_%s%d" % [c, k]] = Vector3(0, 0, 14 if c == "d" else -14)
					hinca["cana_%s%d" % [c, k]] = Vector3(0, 0, -14 if c == "d" else 14)
			o["attack_b"] = [3.8, [[0.0, {}], [0.9, {"nave": Vector3(7, 0, 0), "torre_i": Vector3(0, 0, 8), "torre_d": Vector3(0, 0, -8), "badajo": Vector3(30, 0, 0)}], [1.2, hinca], [2.6, hinca], [3.8, {}]]]
		&"bogavante_reloj": # la chica marca, la grande cobra / las agujas dan la vuelta entera
			hit = "cuerpo"
			o["attack_a"] = [1.8, [[0.0, {}], [0.4, {"brazo_i": Vector3(0, -30, 0), "p:minutero": Vector3(0, 0, 0.12), "brazo_d": Vector3(0, -30, 0)}], [0.55, {"cuerpo": Vector3(0, -8, 0), "p:minutero": Vector3(0, 0, -0.4), "brazo_d": Vector3(20, -40, 0)}], [0.95, {"cuerpo": Vector3(12, 10, 0), "brazo_d": Vector3(56, -10, 0), "dedo": Vector3(0, 40, 0)}], [1.1, {"cuerpo": Vector3(-6, 14, 0), "brazo_d": Vector3(-14, 20, 0), "p:maza": Vector3(0, 0, -0.2)}], [1.8, {}]]]
			var alza := {"cuerpo": Vector3(16, 0, 0), "brazo_d": Vector3(40, 0, 0), "brazo_i": Vector3(40, 0, 0), "cola_0": Vector3(20, 0, 0)}
			o["attack_b"] = [3.4, [[0.0, {}], [0.8, _con(alza, {"aguja_grande": Vector3(0, 0, 60)})], [1.0, _con(alza, {"aguja_grande": Vector3(0, 0, -20)})], [1.6, _con(alza, {"aguja_grande": Vector3(0, 0, -140)})], [2.2, _con(alza, {"aguja_grande": Vector3(0, 0, -260)})], [2.7, {"aguja_grande": Vector3(0, 0, -360), "cuerpo": Vector3(-6, 0, 0)}], [3.4, {"aguja_grande": Vector3(0, 0, -360)}]]]
		&"cantaro_mudo": # abraza / se vuelca y el delta le sale de la panza al piso
			hit = "panza"
			o["attack_a"] = [1.9, [[0.0, {}], [0.55, {"panza": Vector3(9, 0, 0), "brazo_i": Vector3(30, 0, -64), "brazo_d": Vector3(30, 0, 64)}], [0.75, {"panza": Vector3(-5, 0, 0), "brazo_i": Vector3(76, 0, -34), "brazo_d": Vector3(76, 0, 34)}], [1.2, {"panza": Vector3(-14, 0, 0), "brazo_i": Vector3(80, 0, 34), "brazo_d": Vector3(80, 0, -34)}], [1.9, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.8, {"panza": Vector3(14, 0, 0), "e:panza": Vector3(1.07, 0.96, 1.07), "brazo_i": Vector3(-20, 0, -30), "brazo_d": Vector3(-20, 0, 30)}], [1.05, {"panza": Vector3(-24, 0, 0), "e:grieta": Vector3(2.2, 1.3, 1.4), "e:chorro": Vector3(4, 1.6, 4)}], [2.0, {"panza": Vector3(-20, 0, 0), "e:grieta": Vector3(2.4, 1.4, 1.4), "e:charco": Vector3(2.4, 1, 2.4)}], [3.0, {}]]]
		&"caracola_tono": # un silbo corto / sube la escala y la vajilla tiembla
			hit = "concha"
			o["attack_a"] = [1.6, [[0.0, {}], [0.5, {"concha": Vector3(16, 0, 0), "e:bocina": Vector3(0.8, 0.8, 0.9), "tallo_i": Vector3(30, 0, 0), "tallo_d": Vector3(30, 0, 0)}], [0.7, {"concha": Vector3(-16, 0, 0), "e:bocina": Vector3(1.25, 1.25, 1.3), "e:nota": Vector3(2.4, 2.4, 2.4)}], [1.6, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"concha": Vector3(20, 0, 0), "e:pie": Vector3(1.1, 0.85, 1.1)}], [1.0, {"concha": Vector3(26, 0, 0), "vuelta_0": Vector3(0, 40, 0), "e:bocina": Vector3(1.2, 1.2, 1.2), "e:nota": Vector3(1.6, 1.6, 1.6)}], [1.45, {"concha": Vector3(26, 0, 0), "vuelta_0": Vector3(0, 80, 0), "e:bocina": Vector3(1.32, 1.32, 1.2), "e:nota": Vector3(2.2, 2.2, 2.2)}], [1.9, {"concha": Vector3(26, 0, 0), "vuelta_0": Vector3(0, 120, 0), "e:bocina": Vector3(1.45, 1.45, 1.2), "e:nota": Vector3(3, 3, 3)}], [3.2, {}]]]
		&"ermitanio_dedal": # dos puntazos cruzados / cose el aire con la aguja a toda máquina
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.35, {"cuerpo": Vector3(6, 16, 0), "brazo_d": Vector3(0, -40, 0)}], [0.5, {"cuerpo": Vector3(-6, -8, 0), "brazo_d": Vector3(0, 40, 0), "p:aguja": Vector3(0, 0, -0.25)}], [0.8, {"cuerpo": Vector3(-6, 10, 0), "brazo_i": Vector3(0, -40, 0), "p:pinza": Vector3(0, 0, -0.2)}], [1.3, {}]]]
			var claves := [[0.0, {}], [0.7, {"cuerpo": Vector3(12, 0, 0), "brazo_d": Vector3(50, 0, 0), "dedal": Vector3(-10, 0, 0)}]]
			for k in 5:
				claves.append([0.9 + 0.32 * k, {"cuerpo": Vector3(-6, 8 if k % 2 == 0 else -8, 0), "brazo_d": Vector3(-18, 0, 0), "p:aguja": Vector3(0, 0, -0.2)}])
				claves.append([1.06 + 0.32 * k, {"cuerpo": Vector3(6, 0, 0), "brazo_d": Vector3(34, 0, 0)}])
			claves.append([2.8, {}])
			o["attack_b"] = [2.8, claves]
		&"esponja_fiebre": # aspira y escupe el calor / se hincha y sopla por las tres chimeneas
			hit = "cuerpo"
			o["attack_a"] = [2.2, [[0.0, {}], [0.55, {"e:cuerpo": Vector3(0.9, 1.08, 0.9), "brazo_i": Vector3(50, 0, -40), "brazo_d": Vector3(50, 0, 40)}], [0.8, {"e:cuerpo": Vector3(1.18, 0.96, 1.18), "brazo_i": Vector3(60, 0, 20), "brazo_d": Vector3(60, 0, -20)}], [1.55, {"e:cuerpo": Vector3(0.88, 1.05, 0.88), "brazo_i": Vector3(30, 0, -60), "brazo_d": Vector3(30, 0, 60), "e:boca": Vector3(1, 3, 1)}], [2.2, {}]]]
			var bufa := {"cuerpo": Vector3(-14, 0, 0), "e:tubo_0": Vector3(1.3, 0.8, 1.3), "e:tubo_1": Vector3(1.3, 0.8, 1.3), "e:tubo_2": Vector3(1.3, 0.8, 1.3), "e:mercurio": Vector3(1, 2.2, 1)}
			o["attack_b"] = [3.2, [[0.0, {}], [0.85, {"cuerpo": Vector3(12, 0, 0), "e:cuerpo": Vector3(1.14, 1.02, 1.14), "e:mercurio": Vector3(1, 1.8, 1)}], [1.1, bufa], [1.4, {"cuerpo": Vector3(4, 0, 0)}], [1.7, bufa], [2.0, {"cuerpo": Vector3(4, 0, 0)}], [2.3, bufa], [3.2, {}]]]
		&"estrella_manca": # estira la mano, agarra y sopapea / se para en una punta y cae abierta
			hit = "centro"
			var abre := {"dedo_0": Vector3(-30, 0, 0), "dedo_1": Vector3(-30, 0, 0), "dedo_2": Vector3(-30, 0, 0), "dedo_3": Vector3(-30, 0, 0)}
			var agarra := {"dedo_0": Vector3(70, 0, 0), "dedo_1": Vector3(70, 0, 0), "dedo_2": Vector3(70, 0, 0), "dedo_3": Vector3(70, 0, 0), "pulgar": Vector3(40, 0, 30)}
			o["attack_a"] = [1.8, [[0.0, {}], [0.48, _con(abre, {"centro": Vector3(4, -34, 0), "munon": Vector3(-30, 0, 0)})], [0.65, _con(abre, {"centro": Vector3(-14, 34, 0), "munon": Vector3(62, 0, 8), "e:muneca": Vector3(1, 1.7, 1)})], [0.82, _con(agarra, {"centro": Vector3(-10, 30, 0), "munon": Vector3(62, 0, 8), "e:muneca": Vector3(1, 1.4, 1)})], [1.15, _con(agarra, {"centro": Vector3(-6, 60, 0), "munon": Vector3(40, 0, 0), "brazo_i": Vector3(-20, 0, 0)})], [1.8, {}]]]
			o["attack_b"] = [3.1, [[0.0, {}], [0.8, {"p:raiz": Vector3(0, 0.55, 0), "centro": Vector3(20, 0, 40), "muslo_i": Vector3(0, 0, -30), "muslo_d": Vector3(0, 0, 30)}], [1.0, {"centro": Vector3(-20, 0, -10), "p:centro": Vector3(0, -0.22, 0), "muslo_i": Vector3(24, 0, -44), "muslo_d": Vector3(24, 0, 44), "pierna_i": Vector3(0, 0, 40), "pierna_d": Vector3(0, 0, -40), "cima": Vector3(-20, 0, 0)}],
				[1.7, {"centro": Vector3(-20, 0, 0), "p:centro": Vector3(0, -0.22, 0), "muslo_i": Vector3(24, 0, -44), "muslo_d": Vector3(24, 0, 44), "pierna_i": Vector3(0, 0, 40), "pierna_d": Vector3(0, 0, -40), "munon": Vector3(110, 0, 0)}], [2.4, _con({"munon": Vector3(30, 0, 0)}, agarra)], [3.1, {}]]]
		&"garrafa_perlas": # revolea los dos hilos y los cierra / descorcha y larga las cuentas
			hit = "cesto"
			var latigo := func(x: float, z: float) -> Dictionary:
				var d := {}
				for k in 5:
					d["hilo_i%d" % k] = Vector3(x * (1.0 if k == 0 else 0.1), 0, -z * (1.0 if k == 0 else 0.16))
					d["hilo_d%d" % k] = Vector3(x * (1.0 if k == 0 else 0.1), 0, z * (1.0 if k == 0 else 0.16))
				return d
			o["attack_a"] = [1.8, [[0.0, {}], [0.42, _con(latigo.call(10.0, 60.0), {"cesto": Vector3(6, 0, 0)})], [0.6, _con(latigo.call(40.0, 50.0), {"cesto": Vector3(0, 40, 0)})], [1.1, _con(latigo.call(76.0, -40.0), {"cesto": Vector3(-9, 0, 0)})], [1.8, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.4, {"cesto": Vector3(0, 0, 9), "cuello": Vector3(0, 0, -9)}], [0.6, {"cesto": Vector3(0, 0, -9), "cuello": Vector3(0, 0, 9)}], [0.8, {"cesto": Vector3(12, 0, 0), "e:vidrio": Vector3(1.05, 0.95, 1.05)}], [0.95, {"cesto": Vector3(-16, 0, 0), "cuello": Vector3(-14, 0, 0), "p:corcho": Vector3(0, 0.3, 0), "e:llanto": Vector3(1.1, 1.3, 1.1)}], [1.7, {"cesto": Vector3(-8, 0, 0), "p:corcho": Vector3(0, 0.12, 0)}], [2.9, {}]]]
		&"madre_salmuera": # acuna demasiado fuerte / alza los brazos y sube la marea
			o["attack_a"] = [2.0, [[0.0, {}], [0.45, {"torso": Vector3(4, 0, -9), "cuna": Vector3(0, 0, -30), "p:cuna": Vector3(-0.12, 0.05, 0)}], [0.7, {"torso": Vector3(-7, 26, 9), "cuna": Vector3(0, 0, 40), "p:cuna": Vector3(0.18, 0, -0.1)}], [1.1, {"torso": Vector3(-7, -26, -9), "cuna": Vector3(0, 0, -40), "p:cuna": Vector3(-0.18, 0, -0.1)}], [1.5, {"torso": Vector3(-7, 26, 9), "cuna": Vector3(0, 0, 40), "p:cuna": Vector3(0.18, 0, -0.1)}], [2.0, {}]]]
			var pleamar := {"torso": Vector3(8, 0, 0), "brazo_i": Vector3(110, 0, -30), "brazo_d": Vector3(110, 0, 30), "antebrazo_i": Vector3(-30, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "cabeza": Vector3(20, 0, 0), "velo_0": Vector3(-24, 0, 0), "e:espuma": Vector3(1.2, 1.8, 1.2)}
			o["attack_b"] = [3.9, [[0.0, {}], [0.8, {"torso": Vector3(-14, 0, 0), "cabeza": Vector3(-16, 0, 0), "e:agua": Vector3(0.8, 1, 0.8)}], [1.2, pleamar], [2.4, pleamar], [2.9, {"torso": Vector3(-12, 0, 0), "brazo_i": Vector3(30, 0, 0), "brazo_d": Vector3(30, 0, 0), "e:agua": Vector3(1.3, 1, 1.3)}], [3.9, {}]]]
		&"manta_de_cal": # gira y pega con la brocha / pasa la mano de cal, un brochazo por lado
			hit = "cuerpo"
			o["attack_a"] = [1.6, [[0.0, {}], [0.42, {"cuerpo": Vector3(0, -40, 10), "cola_0": Vector3(0, -20, 0), "cola_1": Vector3(0, -20, 0)}], [0.52, {"cuerpo": Vector3(0, 90, -18), "p:cuerpo": Vector3(0, -0.3, 0), "cola_0": Vector3(0, 22, 0), "cola_1": Vector3(0, 22, 0)}], [0.64, {"cuerpo": Vector3(0, 220, -18), "p:cuerpo": Vector3(0, -0.4, 0), "cola_0": Vector3(0, 26, 0), "cola_1": Vector3(0, 26, 0), "cola_2": Vector3(0, 20, 0)}], [0.9, {"cuerpo": Vector3(0, 340, 0)}], [1.6, {"cuerpo": Vector3(0, 360, 0)}]]]
			var pinta := func(s: float) -> Dictionary:
				return {"cuerpo": Vector3(16, 0, 18.0 * s), "p:cuerpo": Vector3(0, 0.12, 0), "cola_0": Vector3(50, 26.0 * s, 0), "cola_1": Vector3(40, 16.0 * s, 0), "cola_2": Vector3(30, 0, 0)}
			o["attack_b"] = [3.0, [[0.0, {}], [0.75, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.35, 0), "ala_i": Vector3(0, 0, -34), "ala_d": Vector3(0, 0, 34)}], [1.0, pinta.call(1.0)], [1.35, pinta.call(-1.0)], [1.7, pinta.call(1.0)], [2.05, pinta.call(-1.0)], [3.0, {}]]]
		&"noria_sedienta": # tres baldes, uno atrás del otro / se planta y la rueda se desboca
			hit = "eje"
			o["attack_a"] = [2.2, [[0.0, {}], [0.6, {"rueda": Vector3(70, 0, 0), "eje": Vector3(6, 0, 0)}], [0.85, {"rueda": Vector3(-20, 0, 0), "eje": Vector3(-8, 0, 0)}], [1.07, {"rueda": Vector3(-65, 0, 0), "eje": Vector3(-10, 0, 0)}], [1.29, {"rueda": Vector3(-110, 0, 0), "eje": Vector3(-12, 0, 0)}], [2.2, {"rueda": Vector3(-180, 0, 0)}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.85, {"rueda": Vector3(80, 0, 0), "eje": Vector3(7, 0, 0), "soga_0": Vector3(40, 0, 0)}], [1.15, {"rueda": Vector3(-30, 0, 0), "eje": Vector3(-6, 0, 0), "e:ojo": Vector3(1.4, 1.4, 1.4)}], [1.6, {"rueda": Vector3(-160, 0, 0), "eje": Vector3(-6, 0, 0)}], [2.05, {"rueda": Vector3(-290, 0, 0), "eje": Vector3(-6, 0, 0)}], [2.6, {"rueda": Vector3(-400, 0, 0)}], [3.4, {"rueda": Vector3(-450, 0, 0)}]]]
		&"ostra_huerfana": # salta y cierra / muestra el grano, llora la luz y aplaude
			hit = "valva"
			o["attack_a"] = [1.5, [[0.0, {}], [0.4, {"tapa": Vector3(44, 0, 0), "p:valva": Vector3(0, 0, 0.16)}], [0.55, {"tapa": Vector3(34, 0, 0), "p:valva": Vector3(0, 0.16, -0.35), "valva": Vector3(-8, 0, 0)}], [0.83, {"tapa": Vector3(-24, 0, 0), "p:valva": Vector3(0, 0, -0.4)}], [1.1, {"tapa": Vector3(-24, 0, 6), "p:valva": Vector3(0, 0, -0.3)}], [1.5, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.8, {"tapa": Vector3(66, 0, 0), "p:grano": Vector3(0, 0.2, 0), "e:brillo": Vector3(2, 2, 2)}], [0.95, {"tapa": Vector3(66, 0, 0), "p:grano": Vector3(0, 0.3, 0), "e:brillo": Vector3(3, 3, 3)}], [1.35, {"tapa": Vector3(20, 0, 0), "p:grano": Vector3(0, 0.06, 0)}], [1.6, {"tapa": Vector3(40, 0, 0)}], [2.05, {"tapa": Vector3(-24, 0, 0), "p:valva": Vector3(0, 0.08, 0)}], [3.0, {}]]]
		&"pepino_marfil": # escupe un diente / se alza y clava la dentadura entera
			o["attack_a"] = [1.6, [[0.0, {}], [0.45, {"torso": Vector3(24, 0, 0), "e:boca": Vector3(0.7, 0.7, 1.2), "p:cuerpo": Vector3(0, 0, 0.08)}], [0.6, {"torso": Vector3(-6, 0, 0), "e:boca": Vector3(1.4, 1.4, 1.2), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.6, {}]]]
			var alza_p := {"torso": Vector3(56, 0, 0), "p:torso": Vector3(0, 0.12, 0), "cola": Vector3(-6, 0, 0), "e:boca": Vector3(1.3, 1.3, 1.3)}
			var muerde := {"torso": Vector3(-16, 0, 0), "e:boca": Vector3(0.85, 0.85, 1.5), "pata_i0": Vector3(30, 0, 0), "pata_d0": Vector3(30, 0, 0)}
			o["attack_b"] = [3.0, [[0.0, {}], [0.8, alza_p], [1.0, muerde], [1.4, alza_p], [1.7, muerde], [2.2, muerde], [3.0, {}]]]
		&"pez_exvoto": # sacude las latas en abanico / inclina la cabeza y manda la procesión
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.38, {"cuerpo": Vector3(0, -50, -10), "cola_0": Vector3(0, -30, 0)}], [0.55, {"cuerpo": Vector3(0, 40, 14), "cola_0": Vector3(0, 40, 0), "aleta_i": Vector3(0, 0, 40), "aleta_d": Vector3(0, 0, 40)}], [1.4, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.8, {"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.25, 0), "e:aureola": Vector3(1.5, 1.5, 1.5)}], [1.0, {"cuerpo": Vector3(-20, 0, 0), "mandibula": Vector3(-26, 0, 0), "e:aureola": Vector3(1.7, 1.7, 1.7)}], [2.3, {"cuerpo": Vector3(-14, 0, 0), "mandibula": Vector3(-20, 0, 0), "e:aureola": Vector3(1.5, 1.5, 1.5)}], [3.2, {}]]]
		&"pez_lagrima": # se deja caer de costado / se achica con cada lágrima que larga
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.35, {"p:cuerpo": Vector3(-0.2, 0.4, 0.1), "cuerpo": Vector3(14, 0, 24)}], [0.5, {"p:cuerpo": Vector3(0.15, -0.55, -0.4), "cuerpo": Vector3(-20, 0, -34), "e:cuerpo": Vector3(1.15, 0.85, 1.15)}], [0.9, {"p:cuerpo": Vector3(0.1, -0.3, -0.2)}], [1.4, {}]]]
			var achica := [[0.0, {}], [0.65, {"cuerpo": Vector3(18, 0, 0), "e:cuerpo": Vector3(1.16, 1.12, 1.16), "e:goteo_i": Vector3(2, 2, 2), "e:goteo_d": Vector3(2, 2, 2)}]]
			for k in 5:
				var s := 1.06 - 0.09 * k
				achica.append([0.85 + 0.36 * k, {"cuerpo": Vector3(-12, 0, 10 if k % 2 == 0 else -10), "e:cuerpo": Vector3(s, s, s)}])
				achica.append([1.02 + 0.36 * k, {"cuerpo": Vector3(6, 0, 0), "e:cuerpo": Vector3(s, s * 1.06, s)}])
			achica.append([3.2, {}])
			o["attack_b"] = [3.2, achica]
		&"rastrillo_ciego": # peina para atrás / levanta el cabezal, clava y arrastra dos pasadas
			hit = "lomo"
			o["attack_a"] = [1.6, [[0.0, {}], [0.42, {"cuello": Vector3(34, 0, 0), "cabezal": Vector3(34, 0, 0)}], [0.6, {"cuello": Vector3(-22, 0, 0), "p:cuello": Vector3(0, 0, -0.18), "cabezal": Vector3(8, 0, 0)}], [1.0, {"cuello": Vector3(-24, 0, 0), "p:cuello": Vector3(0, 0, 0.12), "cabezal": Vector3(-26, 0, 0), "lomo": Vector3(3, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.75, {"lomo": Vector3(12, 0, 0), "cuello": Vector3(50, 0, 0), "cabezal": Vector3(20, 0, 0), "pata_i0": Vector3(24, 0, 0), "pata_d0": Vector3(24, 0, 0)}], [1.0, {"lomo": Vector3(-3, 0, 0), "cuello": Vector3(-24, 0, 0), "cabezal": Vector3(10, 0, 0)}], [1.45, {"lomo": Vector3(6, 0, 0), "cuello": Vector3(30, 14, 0), "cabezal": Vector3(16, 0, 0)}], [1.7, {"lomo": Vector3(-3, 0, 0), "cuello": Vector3(-24, 12, 0), "cabezal": Vector3(10, 0, 0)}], [3.0, {}]]]
		&"recaudador_lagrimas": # mete el embudo y cobra / abre el libro, levanta la mano y cuenta
			o["attack_a"] = [1.6, [[0.0, {}], [0.45, {"torso": Vector3(6, -26, 0), "brazo_d": Vector3(-26, 0, 0), "parpado": Vector3(30, 0, 0)}], [0.65, {"torso": Vector3(-20, 24, 0), "brazo_d": Vector3(50, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "embudo": Vector3(-26, 0, 0), "parpado": Vector3(-34, 0, 0)}], [1.0, {"torso": Vector3(0, 6, 0), "brazo_d": Vector3(60, 0, 0), "antebrazo_d": Vector3(50, 0, 0), "embudo": Vector3(60, 0, 0)}], [1.6, {}]]]
			var cuenta := {"torso": Vector3(-6, 0, 0), "brazo_i": Vector3(40, 0, 0), "antebrazo_i": Vector3(20, 0, 0), "brazo_d": Vector3(120, 0, 14), "parpado": Vector3(-36, 0, 0)}
			for k in 6:
				cuenta["e:ojo_%d" % k] = Vector3(1.35, 1.35, 1.35)
			o["attack_b"] = [3.3, [[0.0, {}], [0.8, {"cabeza": Vector3(-26, 0, 0), "brazo_i": Vector3(44, 0, 0), "antebrazo_i": Vector3(26, 0, 0), "parpado": Vector3(30, 0, 0)}], [1.1, cuenta], [1.9, _con(cuenta, {"cabeza": Vector3(0, 40, 0)})], [2.4, {"torso": Vector3(-14, 0, 0), "brazo_d": Vector3(30, 0, 0), "brazo_i": Vector3(20, 0, 0)}], [3.3, {}]]]
		&"salamanquesa_azul": # planta la mano y la cierra / golpea el piso y lo embaldosa
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.33, {"cuerpo": Vector3(8, 14, 0), "p:cuerpo": Vector3(0, 0.06, 0.1), "pata_d0": Vector3(0, 40, 50)}], [0.48, {"cuerpo": Vector3(0, -8, 0), "p:cuerpo": Vector3(0, 0, -0.35), "pata_d0": Vector3(0, 50, 0), "cana_d0": Vector3(0, 0, 40)}], [0.85, {"cuerpo": Vector3(0, -8, 0), "p:cuerpo": Vector3(0, 0, -0.2), "pata_d0": Vector3(0, 30, 0), "mandibula": Vector3(-26, 0, 0)}], [1.2, {}]]]
			var baldosa := {"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.02, 0), "mandibula": Vector3(-30, 0, 0), "cola_0": Vector3(0, 30, 0), "cola_1": Vector3(0, 30, 0)}
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0.1), "pata_i0": Vector3(0, 0, -30), "pata_d0": Vector3(0, 0, 30)}], [0.9, baldosa], [1.3, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.09, 0.08)}], [1.5, baldosa], [2.6, {}]]]
		&"sifon_vivo": # chupa y muerde / traga por atrás y larga por adelante
			hit = "lomo"
			o["attack_a"] = [2.0, [[0.0, {}], [0.6, {"tubo_a0": Vector3(30, 0, 0), "tubo_a1": Vector3(24, 0, 0), "boca_a": Vector3(30, 0, 0)}], [0.8, {"tubo_a0": Vector3(56, 0, 0), "tubo_a1": Vector3(20, 0, 0), "boca_a": Vector3(10, 0, 0), "e:boca_a": Vector3(1.4, 1.2, 1.4)}], [1.3, {"tubo_a0": Vector3(16, 0, 0), "tubo_a1": Vector3(10, 0, 0), "e:boca_a": Vector3(1.2, 0.8, 1.2)}], [2.0, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.85, {"tubo_a0": Vector3(50, 0, 0), "tubo_a1": Vector3(20, 0, 0), "volante": Vector3(0, 90, 0), "e:labio_a": Vector3(0.7, 1, 0.7)}], [1.1, {"tubo_a0": Vector3(60, 0, 0), "tubo_a1": Vector3(24, 0, 0), "volante": Vector3(0, 180, 0), "e:boca_a": Vector3(1.3, 1.3, 1.3)}], [1.9, {"tubo_a0": Vector3(60, 0, 0), "tubo_a1": Vector3(24, 0, 0), "volante": Vector3(0, 300, 0), "e:lomo": Vector3(1.2, 1.1, 1.1)}], [2.3, {"tubo_a0": Vector3(70, 0, 0), "tubo_a1": Vector3(24, 0, 0), "volante": Vector3(0, 180, 0), "e:boca_a": Vector3(1.5, 1.4, 1.5)}], [2.9, {"tubo_a0": Vector3(40, 0, 0), "volante": Vector3(0, 60, 0)}], [3.6, {}]]]
	var cae := Vector3(0, -1.0, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Sólo compartimos las herramientas de malla, simetría y animación. Cada cuerpo
## nace de una articulación central y su oficio determina los apéndices.
const PAPEL := {
	"hoja": ["tela", "f5dfa8", 0.9, 3, 1],
	"tinta": ["cuero", "201b35", 0.32, 2, 1],
	"lacre": ["cuero", "bc2937", 0.38, 3, 1],
	"oro": ["bronce", "e3ac51", 0.35, 2, 1, 0.76],
	"roble": ["madera_viga", "8b5136", 0.8, 2, 1],
	"verde": ["plumas", "327e74", 0.65, 2, 1],
	"ala": ["membrana", "fde6ab", 0.5, 2, 0.72],
	"gris": ["hierro", "8a99ac", 0.28, 3, 1, 0.8],
}
const LUCES := {"voz": ["4cfbdf", 2.8], "miel": ["ffb135", 2.2]}
var piezas_eco: Array = []
var pares := 0
var vuelo := false

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PAPEL, "eco_")

func _pieza(n: String, pos: Vector3, forma: String, tam: Array, mat: String, giro := Vector3.ZERO, padre := "pecho") -> void:
	_q(piezas_eco, n, padre, pos, giro, forma, tam, mat)

func _base(y: float, patas: int, forma: String, tam: Array, mat: String) -> void:
	pares = patas
	_pz(piezas_eco, "raiz", "", Vector3.ZERO)
	_q(piezas_eco, "pecho", "raiz", Vector3(0, y, 0), Vector3.ZERO, forma, tam, mat)
	for i in pares:
		var z := (i - (pares - 1) * 0.5) * 0.46
		var pierna := "pata%d_*" % i
		var largo := y * 0.48
		_tramo(piezas_eco, pierna, "pecho", Vector3(0.19, 0, z), Vector3(0, 0, 18), largo, 0.12, 0.07, mat)
		_tramo(piezas_eco, "tibia%d_*" % i, pierna, Vector3(0, -largo, 0), Vector3(0, 0, -18), largo, 0.065, 0.04, "oro")
		_pieza("pie%d_*" % i, Vector3(0, -largo, -0.04), "caja", [0.14, 0.12, 0.23], "tinta", Vector3.ZERO, "tibia%d_*" % i)
	if patas == 1:
		_tramo(piezas_eco, "brazo_*", "pecho", Vector3(0.34, 0.23, 0), Vector3(22, 0, 15), 0.61, 0.11, 0.07, mat)
		_pieza("puño_*", Vector3(0, -0.62, 0), "esfera", [0.14], "oro", Vector3.ZERO, "brazo_*")

func _cara(y: float, z: float, mat: String) -> void:
	_pieza("mascara", Vector3(0, y, z), "cono", [0.18, 0.26, 0.36, 7], mat)
	_pieza("ojo_*", Vector3(0.099, 0.025, -0.205), "esfera", [0.045], "voz", Vector3.ZERO, "mascara")

func _alas(plumas: int, mat: String) -> void:
	vuelo = true
	_pieza("ala_*", Vector3(0.22, 0.1, 0), "esfera", [0.09], "oro")
	for i in plumas:
		var a := i * 0.16
		_pieza("pluma%d_*" % i, Vector3(0.43 - a * 0.24, 0, a - 0.22), "prisma", [0.97 - a * 0.4, 0.07, 0.26], mat, Vector3(0, -i * 8, 0), "ala_*")

func _piezas() -> Array:
	match especie:
		&"rastreador_lacre":
			_base(0.63, 2, "capsula", [0.29, 0.68], "lacre")
			_cara(0.14, -0.36, "tinta")
			_pieza("olfato", Vector3(0, 0.1, -0.65), "caja", [0.24, 0.18, 0.32], "lacre")
			_pieza("oreja_*", Vector3(0.15, 0.41, -0.3), "prisma", [0.16, 0.32, 0.12], "oro")
			_pieza("cola", Vector3(0, 0.15, 0.5), "cono", [0.1, 0.02, 0.68], "lacre", Vector3(62, 0, 0))
		&"copista_hueco":
			_base(1.05, 1, "cono", [0.33, 0.46, 0.86, 9], "roble")
			_cara(0.57, 0, "hoja")
			_pieza("hueco", Vector3(0, 0, -0.39), "toro", [0.16, 0.23], "tinta", Vector3(90, 0, 0))
			for i in 5:
				_pieza("rama%d" % i, Vector3((i-2)*0.11, 0.8, 0.14), "cono", [0.055, 0, 0.48], "roble", Vector3(12, 0, (2-i)*17))
		&"lechuza_actas":
			_base(1.18, 0, "esfera", [0.31, 0.76], "hoja")
			_cara(0.28, -0.2, "verde")
			_alas(6, "hoja")
			_pieza("lente_*", Vector3(0.11, 0.31, -0.42), "toro", [0.08, 0.11], "oro", Vector3(90, 0, 0))
		&"polilla_margen":
			_base(1.2, 0, "capsula", [0.14, 0.66], "tinta")
			_cara(0.19, -0.1, "lacre")
			_alas(3, "ala")
			_pieza("abanico_*", Vector3(0.39, -0.25, 0.1), "prisma", [0.53, 0.62, 0.06], "verde", Vector3(0, 0, -44))
			_pieza("antena_*", Vector3(0.21, 0.5, 0), "cono", [0.03, 0.01, 0.48], "oro", Vector3(0, 0, -30))
		&"escribano_ciego":
			_base(1.12, 1, "cono", [0.52, 0.29, 1.34], "verde")
			_cara(0.76, 0, "hoja")
			_pieza("venda", Vector3(0, 0.79, 0), "cono", [0.26, 0.27, 0.1], "lacre")
			_pieza("plumin", Vector3(0, -0.55, -0.37), "prisma", [0.22, 1.28, 0.09], "hoja", Vector3(42, 0, 0), "brazo_d")
		&"cizalla_andante":
			_base(0.52, 3, "caja", [0.48, 0.26, 1.08], "gris")
			_cara(0.18, -0.4, "tinta")
			_pieza("filo_*", Vector3(0.18, 0, -0.86), "prisma", [0.16, 0.98, 0.09], "gris", Vector3(-90, 20, 0))
			_pieza("aro_*", Vector3(0.2, 0, 0.58), "toro", [0.14, 0.21], "lacre")
		&"tintero_errante":
			_base(0.54, 2, "cono", [0.48, 0.34, 0.57, 6], "verde")
			_cara(0, -0.36, "tinta")
			_pieza("boca", Vector3(0, 0.36, 0), "toro", [0.16, 0.27], "oro")
			_pieza("chorro", Vector3(0, 0.49, 0), "cono", [0.16, 0.03, 0.62], "tinta", Vector3(-17, 0, 0))
		&"mordaza_tipo":
			_base(1.0, 1, "caja", [0.78, 0.9, 0.48], "gris")
			_cara(0.62, 0, "roble")
			for i in 6:
				_pieza("tipo%d_*" % i, Vector3(0.35, 0.12*i-0.31, -0.36), "caja", [0.29, 0.1, 0.24], "hoja", Vector3(0, -25, 0))
		&"avispon_cera":
			_base(1.24, 0, "esfera", [0.24], "oro")
			_cara(0.04, -0.29, "tinta")
			_alas(2, "ala")
			for i in 4:
				_pieza("anillo%d" % i, Vector3(0, -i*0.07, 0.21+i*0.12), "esfera", [0.23-i*0.04], "tinta" if i%2 else "miel")
			_pieza("aguja", Vector3(0, -0.39, 0.59), "cono", [0, 0.07, 0.44], "gris")
		&"panalero":
			_base(1.08, 1, "esfera", [0.48, 1.04], "roble")
			_cara(0.52, -0.22, "oro")
			for i in 7:
				_pieza("celda%d" % i, Vector3(0.25*sin(i*PI/3), 0.25*cos(i*PI/3), -0.41) if i<6 else Vector3(0,0,-0.45), "cono", [0.13,0.12,0.23,6], "oro" if i<6 else "miel", Vector3(90,0,0))
		&"babosa_miel":
			_base(0.25, 0, "esfera", [0.44, 0.49], "verde")
			_cara(0.14, -0.36, "oro")
			_pieza("gota", Vector3(0, 0.37, 0.1), "esfera", [0.32, 0.76], "miel")
			_pieza("tentaculo_*", Vector3(0.18, 0.43, -0.39), "capsula", [0.04, 0.49], "verde", Vector3(-20, 0, -16))
		&"ciervo_timbres":
			_base(0.88, 2, "esfera", [0.37, 0.57], "roble")
			_cara(0.41, -0.34, "hoja")
			_pieza("asta_*", Vector3(0.34,0.76,-0.32), "cono", [0.06,0.02,0.79], "roble", Vector3(0,0,-40))
			for i in 3:
				_pieza("timbre%d_*" % i, Vector3(0.3+i*0.14,0.61+i*0.16,-0.32), "cono", [0.09,0.04,0.17], "oro")
		&"liebre_plica":
			_base(0.47, 2, "esfera", [0.29, 0.64], "hoja")
			_cara(0.24,-0.29,"hoja")
			_pieza("pliegue_*", Vector3(0.16,0.65,-0.17), "prisma", [0.22,0.72,0.13], "lacre", Vector3(24,0,-13))
			_pieza("rabo", Vector3(0,0.17,0.31), "esfera", [0.16], "hoja")
		&"galgo_hilo":
			_base(0.73, 2, "caja", [0.37,0.32,0.8], "tinta")
			_cara(0.16,-0.47,"verde")
			_pieza("huso", Vector3(0,0.28,0), "cono", [0.22,0.22,0.64], "lacre", Vector3(0,0,90))
			_pieza("tope_*", Vector3(0.32,0.28,0), "cono", [0.29,0.29,0.06], "oro", Vector3(0,0,90))
		&"corneja_luto":
			_base(1.29,0,"esfera",[0.27,0.65],"tinta")
			_cara(0.21,-0.22,"tinta")
			_alas(5,"tinta")
			_pieza("pico", Vector3(0,0.17,-0.58), "cono", [0.12,0,0.44], "oro", Vector3(-90,0,0))
			_pieza("lazo_*", Vector3(0.09,-0.42,0.17), "caja", [0.11,0.85,0.03], "lacre", Vector3(-25,0,13))
		&"velon_duelo":
			_base(1.01,0,"cono",[0.22,0.18,1.0],"hoja")
			_cara(0.12,-0.16,"lacre")
			_pieza("llama", Vector3(0,0.71,0), "esfera", [0.14,0.5], "voz")
			_pieza("plato", Vector3(0,-0.44,0), "cono", [0.32,0.49,0.18], "oro")
		&"sepulturero_sobres":
			_base(1.07,1,"caja",[0.58,0.76,0.46],"verde")
			_cara(0.56,0,"tinta")
			_pieza("ala_sombrero", Vector3(0,0.73,0), "cono", [0.51,0.24,0.14], "tinta")
			_pieza("mango", Vector3(0,-0.46,0), "capsula", [0.04,1.43], "roble", Vector3.ZERO, "brazo_i")
			_pieza("pala", Vector3(0,-0.78,0), "caja", [0.38,0.44,0.06], "gris", Vector3.ZERO, "mango")
		&"rueda_relevo":
			_base(0.66,0,"toro",[0.5,0.66],"roble")
			piezas_eco.back().mrot = Vector3(0,0,90)
			_cara(0,-0.56,"lacre")
			for i in 6:
				_pieza("radio%d" % i, Vector3.ZERO, "caja", [0.12,1.1,0.06], "oro", Vector3(i*30,0,0))
		&"caracol_buzon":
			_base(0.23,0,"esfera",[0.52,0.46],"verde")
			_cara(0.28,-0.49,"hoja")
			_pieza("buzon", Vector3(0,0.59,0.11), "caja", [0.69,0.84,0.66], "lacre")
			_pieza("ranura", Vector3(0,0.79,-0.23), "caja", [0.53,0.08,0.05], "tinta")
			_pieza("tejado", Vector3(0,1.09,0.11), "prisma", [0.79,0.24,0.77], "oro")
		&"grillo_clave":
			_base(0.51,3,"capsula",[0.22,0.63],"verde")
			_cara(0.09,-0.33,"verde")
			_pieza("arco_*", Vector3(0.33,0.24,0.29), "capsula", [0.09,0.84], "lacre", Vector3(45,0,-18))
			for i in 5:
				_pieza("tecla%d" % i, Vector3(0,0.29,0.12*i-0.19), "caja", [0.45,0.06,0.09], "hoja")
		&"notario_final":
			_base(1.22,1,"cono",[0.59,0.34,1.72,8],"tinta")
			_cara(0.83,-0.15,"oro")
			_pieza("folio_*", Vector3(0.26,0.04,-0.47), "caja", [0.51,0.67,0.08], "hoja", Vector3(16,26,0))
			_pieza("aureola", Vector3(0,0.86,0.17), "toro", [0.44,0.49], "voz", Vector3(90,0,0))
		&"sello_real":
			_base(1.04,0,"cono",[0.58,0.46,0.33,10],"oro")
			_cara(0,-0.42,"lacre")
			_pieza("pomo", Vector3(0,0.48,0), "cono", [0.16,0.32,0.73], "roble")
			_pieza("cuño", Vector3(0,-0.23,0), "cono", [0.52,0.52,0.16,8], "lacre")
			_pieza("gema", Vector3(0,0.83,0), "esfera", [0.19], "voz")
	return piezas_eco

func _andares() -> Dictionary:
	var ciclos := {}
	for modo: String in ["idle", "walk", "run"]:
		var quieto := modo == "idle"
		var ritmo := 2.4 if quieto else (0.92 if modo == "walk" else 0.58)
		var paso := 3 if quieto else (26 if modo == "walk" else 42)
		var pistas := [["pecho", "p", Vector3(0, 0.08 if vuelo else 0.025, 0), 0.0, 2],
			["mascara", Vector3(4, 9, 0), 0.2, 1]]
		for lado: String in ["i", "d"]:
			var fase := 0.0 if lado == "i" else 0.5
			for i in pares:
				pistas.append(["pata%d_%s" % [i, lado], Vector3(paso, 0, 0), fase + 0.5 * (i%2), 1])
				pistas.append(["tibia%d_%s" % [i, lado], Vector3(-paso*0.45, 0, 0), fase + 0.5 * (i%2) + 0.2, 1])
			if pares == 1:
				pistas.append(["brazo_" + lado, Vector3(-paso, 0, 0), fase, 1])
			if vuelo:
				pistas.append(["ala_" + lado, Vector3(0, 0, 33), fase, 6 if quieto else 3])
		if especie == &"rueda_relevo" and not quieto:
			pistas.append(["pecho", Vector3(32, 0, 0), 0.0, 2])
		ciclos[modo] = [ritmo, pistas]
	return ciclos

func _golpes() -> Dictionary:
	var poses := {}
	var ataque := {"pecho": Vector3(-23, 0, 0), "p:pecho": Vector3(0, 0, -0.38)}
	if pares == 1:
		ataque["brazo_d"] = Vector3(76, 0, -20)
	poses["attack_a"] = [1.1, [[0.0, {}], [0.34, {"pecho": Vector3(15, -23, 0)}], [0.48, ataque], [1.1, {}]]]
	poses["attack_b"] = [1.65, [[0.0, {}], [0.64, {"p:pecho": Vector3(0, 0.23, 0.1), "mascara": Vector3(27, 0, 0)}],
		[0.9, {"p:pecho": Vector3(0, -0.17, -0.22), "pecho": Vector3(-15, 0, 0)}], [1.65, {}]]]
	poses["cast"] = poses["attack_b"]
	return _comunes(poses, "pecho", Vector3(0, 0.28, 0), Vector3(0, 0, 84))

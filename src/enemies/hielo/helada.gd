extends RefCounted
## Los cuarenta golpes de los bichos de El Hielo Prometido (Cordillera de Cristal): dos por especie, uno de cerca con el cuerpo y
## uno grande con placas de hielo, ninguno repetido. En data: "shape": &"helada", "fx": cuál. En los grandes el piso se escarcha
## por turnos y se derrite por turnos: lo primero que se heló es lo primero que se vuelve agua, y al quebrarse el hielo solo pega
## lo que sigue duro. Hay que pararse donde ya está mojado.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const HIELO := Color("a6dcff") ## escarcha: si sigue ahí cuando se quiebra, pega
const AGUA := Color("2f56d8") ## ya se derritió: acá no pasa nada
const ASERRIN := Color("e0a860") ## tapado con aserrín: este no se derrite

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"zarpa_y_zarpa": _zarpa_y_zarpa(e, a, o, dir, r)
		&"chorro_de_soda": _chorro_de_soda(e, a, o, dir, r)
		&"barril_cuesta_abajo": _barril_cuesta_abajo(e, a, o, dir, r)
		&"vuelta_de_manija": _vuelta_de_manija(e, a, o, dir)
		&"punta_de_barquillo": _punta_de_barquillo(e, a, o, dir, r)
		&"varas_del_carro": _varas_del_carro(e, a, o, dir, r)
		&"aserrada": _aserrada(e, a, o, dir, r)
		&"picoteo_en_grados": _picoteo_en_grados(e, a, o, dir, r)
		&"aplaste_tibio": _aplaste_tibio(e, a, o, dir)
		&"cucharada": _cucharada(e, a, o, dir, r)
		&"colmillos_de_gancho": _colmillos_de_gancho(e, a, o, dir, r)
		&"pinchazo_y_coletazo": _pinchazo_y_coletazo(e, a, o, dir, r)
		&"estocada_con_rosca": _estocada_con_rosca(e, a, o, dir, r)
		&"pasada_de_rallador": _pasada_de_rallador(e, a, o, dir)
		&"aguijon_astillado": _aguijon_astillado(e, a, o, dir, r)
		&"tenaza_de_reparto": _tenaza_de_reparto(e, a, o, dir, r)
		&"panazo_mojado": _panazo_mojado(e, a, o, dir, r)
		&"tres_mordiscos": _tres_mordiscos(e, a, o, dir)
		&"temblor_de_plato": _temblor_de_plato(e, a, o, dir)
		&"zigzag_corto": _zigzag_corto(e, a, o, dir)
		&"ronda_de_osera": _ronda_de_osera(e, a, o, dir)
		&"panzazo_largo": _panzazo_largo(e, a, o, dir, r)
		&"pelota_que_pica": _pelota_que_pica(e, a, o, dir, r)
		&"batido_en_espiral": _batido_en_espiral(e, a, at, dir)
		&"tres_gustos": _tres_gustos(e, a, at, dir)
		&"barras_en_fila": _barras_en_fila(e, a, o, dir)
		&"cuadricula_de_corte": _cuadricula_de_corte(e, a, at, dir)
		&"sube_y_baja": _sube_y_baja(e, a, o, dir)
		&"fiebre_alta": _fiebre_alta(e, a, at)
		&"cada_seis_horas": _cada_seis_horas(e, a, at, dir)
		&"puerta_de_la_nevera": _puerta_de_la_nevera(e, a, o, dir, r)
		&"picar_la_barra": _picar_la_barra(e, a, at, dir)
		&"de_agujero_en_agujero": _de_agujero_en_agujero(e, a, at, dir)
		&"nieve_rallada": _nieve_rallada(e, a, at, dir)
		&"panal_de_granizo": _panal_de_granizo(e, a, at, dir)
		&"puerta_a_puerta": _puerta_a_puerta(e, a, o, dir, at)
		&"panos_frios": _panos_frios(e, a, at, dir)
		&"jarabe_corrido": _jarabe_corrido(e, a, o, dir, r)
		&"ocho_porciones": _ocho_porciones(e, a, at, dir)
		&"tapar_con_aserrin": _tapar_con_aserrin(e, a, at, dir)

## Aviso mientras prepara: de cerca, por dónde pega; de lejos, dónde se va a escarchar. El orden de las placas se ve después.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	var at := V._clamped(e, a, o + V._flat(to))
	match StringName(a.fx):
		&"varas_del_carro", &"aserrada", &"picoteo_en_grados", &"barril_cuesta_abajo", &"estocada_con_rosca", &"pinchazo_y_coletazo", &"tenaza_de_reparto":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"vuelta_de_manija", &"temblor_de_plato", &"aplaste_tibio": return Telegraph.spawn(e, &"circle", o, dir, 1.9, 0.0, col, w)
		&"punta_de_barquillo", &"cucharada", &"aguijon_astillado": return Telegraph.spawn(e, &"circle", o + dir * reach * 0.7, dir, 0.9, 0.0, col, w)
		&"panzazo_largo", &"pelota_que_pica", &"jarabe_corrido": return Telegraph.spawn(e, &"line", o, dir, reach, 1.6, HIELO, w)
		&"barras_en_fila", &"sube_y_baja": return Telegraph.spawn(e, &"line", o, dir, 11.0, 5.0, HIELO, w)
		&"puerta_de_la_nevera": return Telegraph.spawn(e, &"cone", o, dir, reach, 110.0, HIELO, w)
		&"ronda_de_osera": return Telegraph.spawn(e, &"circle", o, dir, 5.0, 0.0, HIELO, w)
	if StringName(a.get("kind", "melee")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 90.0)), col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 2.0, 0.0, HIELO, w)


# --- Placas ---

## Una placa redonda que se escarcha a los `nace` y se quiebra, pegando, a los `quiebra`.
static func _duro(e: Enemy, a: Dictionary, nace: float, quiebra: float, at: Vector3, r: float, mult: float, ya := {}, rumbo := Vector3.ZERO) -> void:
	V._later(e, nace, func() -> void: R._charco(e, a, quiebra - nace, HIELO, at, r, mult, ya, rumbo))

## Una placa redonda que llega tarde al quiebre: a los `seca` ya es agua, y se queda marcada como lugar seguro hasta el final.
static func _blando(e: Enemy, nace: float, seca: float, hasta: float, at: Vector3, r: float) -> void:
	var p := R._piso(at)
	V._later(e, nace, func() -> void: Telegraph.spawn(e, &"circle", p, Vector3.FORWARD, r, 0.0, HIELO, seca - nace, true))
	V._later(e, seca, func() -> void: Telegraph.spawn(e, &"circle", p, Vector3.FORWARD, r, 0.0, AGUA, hasta - seca, true))

## Lo mismo, en barras.
static func _barra(e: Enemy, a: Dictionary, nace: float, quiebra: float, at: Vector3, dir: Vector3, largo: float, ancho: float, mult: float, ya := {}, rumbo := Vector3.ZERO) -> void:
	V._later(e, nace, func() -> void: R._tira(e, a, quiebra - nace, HIELO, at, dir, largo, ancho, mult, ya, rumbo))

static func _barra_blanda(e: Enemy, nace: float, seca: float, hasta: float, at: Vector3, dir: Vector3, largo: float, ancho: float) -> void:
	var p := R._piso(at)
	V._later(e, nace, func() -> void: Telegraph.spawn(e, &"line", p, dir, largo, ancho, HIELO, seca - nace, true))
	V._later(e, seca, func() -> void: Telegraph.spawn(e, &"line", p, dir, largo, ancho, AGUA, hasta - seca, true))

## Lo mismo, en gajos.
static func _gajo(e: Enemy, a: Dictionary, nace: float, quiebra: float, at: Vector3, dir: Vector3, r: float, arco: float, mult: float, ya := {}) -> void:
	V._later(e, nace, func() -> void: R._gajo(e, a, quiebra - nace, HIELO, at, dir, r, arco, mult, ya))

static func _gajo_blando(e: Enemy, nace: float, seca: float, hasta: float, at: Vector3, dir: Vector3, r: float, arco: float) -> void:
	var p := R._piso(at)
	V._later(e, nace, func() -> void: Telegraph.spawn(e, &"cone", p, dir, r, arco, HIELO, seca - nace, true))
	V._later(e, seca, func() -> void: Telegraph.spawn(e, &"cone", p, dir, r, arco, AGUA, hasta - seca, true))

static func _mano() -> float:
	return 1.0 if randf() < 0.5 else -1.0


# --- De cerca ---

## Oso: un zarpazo por cada lado y, sin levantar la cabeza, se deja caer adelante con todo lo que pesa.
static func _zarpa_y_zarpa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, HIELO, o, R._gira(dir, 34.0), r, 80.0, 0.55)
	R._gajo(e, a, 0.28, HIELO, o, R._gira(dir, -34.0), r, 80.0, 0.55)
	R._charco(e, a, 0.8, HIELO, o + dir * 1.7, 1.7, 0.9)

## Pingüino: aprieta la palanca y barre con el chorro. Se le va acabando el gas: cada tirita es más corta.
static func _chorro_de_soda(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	var s := _mano()
	for k in 6:
		R._tira(e, a, 0.09 * k, HIELO, o, R._gira(dir, (40.0 - 16.0 * k) * s), r * (1.0 - 0.1 * k), 0.5, 0.8, ya)

## Foca: empuja el barril con el hocico. Rueda para adelante, y en cada vuelta pisa más ancho.
static func _barril_cuesta_abajo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 3:
		var ancho := 1.1 + 0.6 * k
		R._tira(e, a, 0.24 * k, HIELO, o + dir * r * (0.2 + 0.28 * k) - l * ancho * 0.5, l, ancho, r * 0.26, 0.5, {}, dir)

## Sorbetera: la manija da una vuelta entera y le pega a todo lo que está al lado, dos veces en el mismo lugar por donde empezó.
static func _vuelta_de_manija(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var s := _mano()
	var ya := {}
	for k in 9:
		if k == 8:
			ya = {}
		var d := R._gira(dir, 45.0 * k * s)
		R._tira(e, a, 0.075 * k, HIELO, o + d * 0.4, d, 1.9 + 0.1 * k, 0.8, 0.75, ya, R._gira(d, 90.0 * s))

## Barquillo: clava la punta en un redondel chiquito y las migas saltan para adelante.
static func _punta_de_barquillo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var p := o + dir * r * 0.7
	R._charco(e, a, 0.0, HIELO, p, 0.8, 1.0)
	for k in 3:
		R._charco(e, a, 0.3 + 0.08 * k, HIELO, p + R._gira(dir, -50.0 + 50.0 * k) * 1.5, 0.55, 0.35)

## Carro: las dos varas entran juntas, con lugar en el medio; el que se quedó en el medio recibe el pescante.
static func _varas_del_carro(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.0, HIELO, o + l * s * 0.9, dir, r, 0.55, 0.8, ya)
	R._tira(e, a, 0.42, HIELO, o - dir * 0.2, dir, r + 0.2, 1.2, 0.8)

## Alce: mete la sierra, la trae y la vuelve a meter. El diente corta también cuando vuelve.
static func _aserrada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 4:
		var va := k % 2 == 0
		R._tira(e, a, 0.17 * k, HIELO, o + dir * (0.2 if va else r * (0.6 + 0.13 * k)), dir if va else -dir, r * (0.6 + 0.13 * k) - 0.2, 0.75, 0.34)

## Flamenco: cuatro picotazos en la misma línea, uno por grado: cada uno más lejos y más ancho.
static func _picoteo_en_grados(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 4:
		R._charco(e, a, 0.14 * k, HIELO, o + dir * r * (0.3 + 0.22 * k), 0.45 + 0.14 * k, 0.4 + 0.08 * k)

## Bolsa: salta, cae sentada y el agua que tiene adentro sale para los costados. Al lado de ella, después del salto, no hay nada.
static func _aplaste_tibio(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	R._charco(e, a, 0.0, HIELO, o + dir * 0.7, 1.5, 0.9)
	R._aro(e, a, 0.45, HIELO, o + dir * 0.7, 2.1, 3.3, 0.45, 1.0)

## Frasco: baja la cuchara y la trae de vuelta, con lo que tenga adentro.
static func _cucharada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, HIELO, o + dir * r * 0.75, 0.9, 0.7)
	R._tira(e, a, 0.35, HIELO, o + dir * r, -dir, r * 0.7, 1.0, 0.45, {}, -dir)
	R._gajo(e, a, 0.8, HIELO, o, dir, 1.9, 120.0, 0.5)

## Mamut: los colmillos son las tenazas de agarrar barras. Cierran de afuera para adentro, y después pisa.
static func _colmillos_de_gancho(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 2:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			var d := R._gira(dir, (58.0 - 34.0 * k) * s)
			R._gajo(e, a, 0.22 * k, HIELO, o, d, r, 34.0 + 18.0 * k, 0.6, ya, -1.0)
	for s: float in [-1.0, 1.0]:
		R._charco(e, a, 0.85 + 0.12 * s, HIELO, o + dir * 1.6 + C._lado(dir) * s * 1.1, 1.25, 0.55)

## Langostino: dos pinchazos finos y paralelos, y un coletazo para atrás por si alguien dio la vuelta.
static func _pinchazo_y_coletazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 2:
		R._tira(e, a, 0.2 * k, HIELO, o + l * (0.35 - 0.7 * k), dir, r, 0.4, 0.6)
	R._gajo(e, a, 0.55, HIELO, o, -dir, r * 0.75, 130.0, 0.7)

## Narval: el cuerno entra girando. Primero es una aguja; cuando la rosca termina de pasar, es un túnel.
static func _estocada_con_rosca(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		R._tira(e, a, 0.16 * k, HIELO, o, dir, r * (1.0 - 0.15 * k), 0.35 + 0.65 * k, 0.45)

## Pangolín: se hace una bola y pasa para allá, para acá y para allá, cada vez un poco más adelante.
static func _pasada_de_rallador(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	for k in 3:
		var va := l if k % 2 == 0 else -l
		R._tira(e, a, 0.22 * k, HIELO, o + dir * (0.8 + 0.85 * k) - va * 1.6, va, 3.2, 0.8, 0.5, {}, va)

## Abejorro: clava el aguijón y se lo deja puesto. El aguijón es un granizo y estalla en tres astillas.
static func _aguijon_astillado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var p := o + dir * r * 0.7
	R._charco(e, a, 0.0, HIELO, p, 0.6, 0.8)
	for k in 3:
		R._tira(e, a, 0.5, HIELO, p, R._gira(dir, 60.0 + 120.0 * k), 2.2, 0.45, 0.45)

## Repartidor: abre la tenaza, la cierra adelante y levanta la barra. La barra se le cae siempre un paso más allá.
static func _tenaza_de_reparto(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		var desde := o + dir * 0.3 + C._lado(dir) * s * 1.5
		var va := V._flat(o + dir * r * 0.85 - desde).normalized()
		R._tira(e, a, 0.0, HIELO, desde, va, r * 0.95, 0.6, 0.8, ya, -C._lado(dir) * s)
	R._tira(e, a, 0.65, HIELO, o + dir * r * 0.95 - C._lado(dir) * 0.9, C._lado(dir), 1.8, 1.0, 0.65, {}, dir)

## Dama: un latigazo de paño por la izquierda, otro por la derecha, y lo escurre de punta.
static func _panazo_mojado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 2:
		var s := 1.0 if k == 0 else -1.0
		R._gajo(e, a, 0.25 * k, HIELO, o + C._lado(dir) * s * 0.5, R._gira(dir, 20.0 * s), r * 0.8, 110.0, 0.5)
	for k in 3:
		R._charco(e, a, 0.7 + 0.1 * k, HIELO, o + dir * (1.2 + 1.1 * k), 0.5, 0.35)

## Glotón: tres mordiscos, y para cada uno da un paso. No mastica entre uno y otro.
static func _tres_mordiscos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 3:
		R._gajo(e, a, 0.19 * k, HIELO, o + dir * 0.9 * k + C._lado(dir) * (0.4 if k == 1 else -0.2), dir, 1.8, 74.0, 0.5, {}, -1.0)

## Budín: tiembla. El temblor sale, entra y vuelve a salir.
static func _temblor_de_plato(e: Enemy, a: Dictionary, o: Vector3, _dir: Vector3) -> void:
	R._charco(e, a, 0.0, HIELO, o, 1.4, 0.5)
	R._aro(e, a, 0.3, HIELO, o, 1.5, 2.6, 0.45, -1.0)
	R._charco(e, a, 0.62, HIELO, o, 2.1, 0.5)

## Armiño: tres tiros en diagonal, a los costados del que tiene enfrente, y el cuarto vuelve derecho por el medio.
static func _zigzag_corto(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var s := _mano()
	var p := o
	for k in 3:
		var d := R._gira(dir, 48.0 * s)
		R._tira(e, a, 0.13 * k, HIELO, p, d, 1.7, 0.6, 0.4)
		p += d * 1.6
		s = -s
	R._tira(e, a, 0.5, HIELO, o + dir * 3.9, -dir, 2.6, 0.6, 0.45, {}, -dir)


# --- Con placas ---

## Oso: escarcha su osera en ronda, de a un sexto. Los dos primeros ya chorrean cuando se despereza: hay que entrar por ahí.
static func _ronda_de_osera(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var s := _mano()
	for k in 6:
		var d := R._gira(dir, 60.0 * k * s)
		if k < 2:
			_gajo_blando(e, 0.13 * k, 1.05 + 0.15 * k, 1.75, o, d, 5.2, 58.0)
		else:
			_gajo(e, a, 0.13 * k, 1.75, o, d, 5.2, 58.0, 0.95)

## Pingüino: se tira de panza. El tobogán se hiela de adelante para allá y se derrite igual: el final está duro y salpica.
static func _panzazo_largo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var paso := r / 5.0
	for k in 5:
		var p := o + dir * paso * k
		if k < 2:
			_barra_blanda(e, 0.1 * k, 1.0 + 0.1 * k, 1.6, p, dir, paso, 2.0)
		else:
			_barra(e, a, 0.1 * k, 1.35 + 0.1 * k, p, dir, paso, 2.0, 0.8)
	for s: float in [-1.0, 1.0]:
		_barra(e, a, 0.9, 1.85, o + dir * r * 0.95, R._gira(dir, 60.0 * s), 3.4, 1.0, 0.55)

## Foca: la pelota pica cuatro veces, cada vez más lejos y más grande, y deja una placa por pique. Se rompen las dos últimas.
static func _pelota_que_pica(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 4:
		var p := o + dir * r * (0.28 + 0.24 * k) + C._lado(dir) * (0.9 if k % 2 == 0 else -0.9)
		V._later(e, 0.28 * k, func() -> void: EnemyAttacks.beam_visual(e, p + Vector3.UP * 3.0, p + Vector3.UP * 0.2, &"hielo", 0.12))
		if k < 2:
			_blando(e, 0.28 * k, 0.95 + 0.28 * k, 1.9, p, 1.2 + 0.35 * k)
		else:
			_duro(e, a, 0.28 * k, 1.9, p, 1.2 + 0.35 * k, 0.9)

## Sorbetera: bate de adentro para afuera. El centro se corta primero, y ahí adentro queda agua.
static func _batido_en_espiral(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	_blando(e, 0.0, 0.95, 2.05, at, 1.25)
	var ya := {}
	for k in 10:
		_duro(e, a, 0.12 + 0.09 * k, 1.55 + 0.05 * k, at + R._gira(dir, 47.0 * k * s) * (1.9 + 0.24 * k), 1.0, 0.8, ya)

## Barquillo: tres bochas, una encima de la otra. La de abajo se chorrea; las otras dos se caen para los costados.
static func _tres_gustos(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	_blando(e, 0.0, 1.0, 2.1, at, 1.7)
	var l := C._lado(dir) * _mano()
	for k in 2:
		var p := at + l * (2.6 if k == 0 else -2.6) + dir * 0.4
		_duro(e, a, 0.35 + 0.3 * k, 1.5 + 0.35 * k, p, 1.9 - 0.3 * k, 0.9)
		for j in 3: # las gotas
			_duro(e, a, 0.7 + 0.3 * k, 1.75 + 0.35 * k, p + R._gira(dir, 30.0 + 120.0 * j) * 2.7, 0.55, 0.4)

## Carro: descarga barras atravesadas, una cada dos pasos. Se rompen salteadas: las pares primero y las impares después.
static func _barras_en_fila(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 6:
		var p := o + dir * (1.8 + 1.7 * k) - l * 3.0
		if k == 0:
			_barra_blanda(e, 0.0, 0.9, 2.2, p, l, 6.0, 1.3)
		else:
			_barra(e, a, 0.1 * k, 1.3 if k % 2 == 0 else 2.1, p, l, 6.0, 1.3, 0.65, {}, dir)

## Alce: marca la laguna como para sacar bloques: tres cortes a lo largo y tres a lo ancho. El primero de cada lado se cierra solo.
static func _cuadricula_de_corte(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var ya := {}
	for k in 3:
		var p := at - dir * 4.0 + l * (2.6 - 2.6 * k)
		var q := at - l * 4.0 + dir * (2.6 - 2.6 * k)
		if k == 0:
			_barra_blanda(e, 0.0, 1.0, 1.9, p, dir, 8.0, 0.9)
			_barra_blanda(e, 0.35, 1.2, 1.9, q, l, 8.0, 0.9)
		else:
			_barra(e, a, 0.12 * k, 1.9, p, dir, 8.0, 0.9, 0.85, ya)
			_barra(e, a, 0.35 + 0.12 * k, 1.9, q, l, 8.0, 0.9, 0.85, ya)

## Flamenco: el frío sube como en el vidrio, franja por franja, y con la fiebre vuelve a bajar. Primero rompe lejos; después, cerca.
static func _sube_y_baja(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 5:
		var p := o + dir * (1.4 + 2.0 * k) - l * 2.5
		if k < 2:
			_barra_blanda(e, 0.12 * k, 0.85 + 0.1 * k, 1.5, p, l, 5.0, 1.8)
			_barra(e, a, 1.5, 2.35, p, l, 5.0, 1.8, 0.7, {}, dir)
		else:
			_barra(e, a, 0.12 * k, 1.5, p, l, 5.0, 1.8, 0.7, {}, dir)

## Bolsa: todo alrededor hiela, menos la frente, que quema. Cuando la rueda se parte, la frente se hiela también.
static func _fiebre_alta(e: Enemy, a: Dictionary, at: Vector3) -> void:
	_blando(e, 0.0, 0.7, 1.45, at, 1.7)
	V._later(e, 0.15, func() -> void: R._aro(e, a, 1.3, HIELO, at, 1.9, 4.6, 0.85, 1.0))
	_duro(e, a, 1.45, 2.3, at, 1.9, 0.8)

## Frasco: una dosis cada seis horas. La aguja da la vuelta y va tocando las cuatro; la primera ya se derritió, y la última pega más.
static func _cada_seis_horas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 4:
		var p := at + R._gira(dir, -90.0 * k) * 2.7
		if k == 0:
			_blando(e, 0.0, 0.9, 2.5, p, 1.5)
		else:
			_duro(e, a, 0.2 * k, 1.1 + 0.4 * k, p, 1.5, 0.6 + 0.12 * k)
		_barra(e, a, 0.2 + 0.2 * k, 1.1 + 0.4 * k, at, R._gira(dir, -90.0 * k - 45.0), 4.4, 0.5, 0.4)
	_duro(e, a, 0.5, 1.5, at, 0.9, 0.6)

## Mamut: abre la puerta de la nevera. El frío sale en cinco chorros de izquierda a derecha, y atrás bajan los tres estantes.
static func _puerta_de_la_nevera(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := _mano()
	for k in 5:
		var d := R._gira(dir, (48.0 - 24.0 * k) * s)
		if k < 2:
			_gajo_blando(e, 0.1 * k, 0.95 + 0.12 * k, 1.65, o, d, r, 22.0)
		else:
			_gajo(e, a, 0.1 * k, 1.65, o, d, r, 22.0, 0.95)
	for k in 3:
		_duro(e, a, 1.4, 2.3 + 0.12 * k, o + R._gira(dir, 36.0 * s) * r * (0.35 + 0.28 * k), 1.3, 0.6)

## Langostino: pica la barra sin mirar: nueve agujeros. Los tres primeros se llenan de agua y los demás saltan a la vez.
static func _picar_la_barra(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var giro := randf() * 360.0
	var ya := {}
	for k in 9:
		var p := at + R._gira(dir, giro + 137.5 * k) * (1.35 * sqrt(float(k)))
		V._later(e, 0.11 * k, func() -> void: EnemyAttacks.beam_visual(e, p + Vector3.UP * 1.6, p, &"hielo", 0.05))
		if k < 3:
			_blando(e, 0.11 * k, 1.0 + 0.11 * k, 1.95, p, 1.05)
		else:
			_duro(e, a, 0.11 * k, 1.95, p, 1.05, 0.85, ya)

## Narval: sale por un agujero, se mete y sale por otro. El hielo se raja de un agujero al siguiente.
static func _de_agujero_en_agujero(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var puntos: Array[Vector3] = []
	for k in 5: # una estrella
		puntos.append(at + R._gira(dir, 144.0 * k) * 3.6)
	for k in 5:
		if k == 0:
			_blando(e, 0.0, 0.8, 2.3, puntos[0], 1.3)
		else:
			_duro(e, a, 0.2 * k, 1.1 + 0.26 * k, puntos[k], 1.2, 0.6)
			var va := V._flat(puntos[k] - puntos[k - 1])
			_barra(e, a, 0.2 * k, 1.1 + 0.26 * k, puntos[k - 1] + va.normalized() * 1.3, va.normalized(), va.length() - 2.6, 0.8, 0.5)

## Pangolín: rueda alrededor y va dejando ralladura en rayos. Se rompen salteados; donde arrancó, ya es agua.
static func _nieve_rallada(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	for k in 10:
		var d := R._gira(dir, 36.0 * k * s)
		if k < 3:
			_barra_blanda(e, 0.08 * k, 1.0 + 0.08 * k, 2.2, at + d * 0.8, d, 3.8, 0.9)
		else:
			_barra(e, a, 0.08 * k, 1.5 if k % 2 == 1 else 2.05, at + d * 0.8, d, 3.8, 0.95, 0.7)

## Abejorro: un panal de siete celdas. Se rompen cuatro; las tres que se salvaron se vuelven a helar enseguida.
static func _panal_de_granizo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var giro := _mano() * 30.0
	for k in 7:
		var p := at + (Vector3.ZERO if k == 6 else R._gira(dir, giro + 60.0 * k) * 2.5)
		if k % 2 == 0 and k < 6: # un triángulo de celdas blandas
			_blando(e, 0.05 * k, 0.9, 1.5, p, 1.2)
			_duro(e, a, 1.5, 2.3, p, 1.25, 0.75)
		else:
			_duro(e, a, 0.05 * k, 1.5, p, 1.25, 0.75)

## Repartidor: golpea en cuatro puertas y deja una barra en cada una. En la primera nadie atendió y se derritió en el umbral.
static func _puerta_a_puerta(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	var largo := maxf(V._flat(at - o).length() + 2.5, 7.0)
	for k in 4:
		var s := 1.0 if k % 2 == 0 else -1.0
		var p := o + dir * largo * (0.25 + 0.25 * k) + l * s * 0.4
		if k == 0:
			_barra_blanda(e, 0.0, 0.9, 2.4, p, l * s, 3.4, 1.7)
		else:
			_barra(e, a, 0.25 * k, 1.35 + 0.35 * k, p, l * s, 3.4, 1.7, 0.75, {}, l * s)
			_barra(e, a, 0.25 * k, 1.35 + 0.35 * k, p - l * s * 0.4, -l * s, 2.0, 0.6, 0.4)

## Dama: tiende ocho paños fríos como un tablero. Primero gotean los claros; después los cambia por los otros.
static func _panos_frios(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 9:
		if k == 4:
			continue
		var p := at + l * (2.3 * (k % 3) - 2.3) + dir * (2.3 * (k / 3) - 3.4)
		if k % 2 == 0:
			_barra_blanda(e, 0.0, 0.85, 1.45, p, dir, 2.2, 2.2)
			_barra(e, a, 1.45, 2.3, p, dir, 2.2, 2.2, 0.8)
		else:
			_barra(e, a, 0.2, 1.45, p, dir, 2.2, 2.2, 0.8)

## Glotón: se le derrama el jarabe en una ese larga. Se derrite desde sus pies: lo de allá sigue duro cuando se parte.
static func _jarabe_corrido(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := _mano()
	var ya := {}
	for k in 9:
		var p := o + dir * r * (0.14 + 0.115 * k) + C._lado(dir) * s * 2.1 * sin(k * 0.95)
		if k < 4:
			_blando(e, 0.07 * k, 0.8 + 0.12 * k, 1.7, p, 1.1)
		else:
			_duro(e, a, 0.07 * k, 1.3 + 0.1 * k, p, 1.25, 0.85, ya)

## Budín: ocho porciones. Se sirve primero una mitad y después la otra; la porción del cumpleañero nadie la toca.
static func _ocho_porciones(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var primera := randi() % 8
	for k in 8:
		var d := R._gira(dir, 45.0 * (primera + k))
		if k == 0:
			_gajo_blando(e, 0.0, 0.9, 2.3, at, d, 4.6, 44.0)
		else:
			_gajo(e, a, 0.06 * k, 1.5 if k < 5 else 2.3, at, d, 4.6, 44.0, 0.8)

## Armiño: escarcha seis redondeles y les tira aserrín a tres. Al revés que con los demás: lo tapado aguanta y lo destapado se va.
static func _tapar_con_aserrin(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var tapados := [0, 2, 3] if randf() < 0.5 else [1, 4, 5]
	var ya := {}
	for k in 6:
		var p := at + R._gira(dir, 60.0 * k + 30.0) * 2.4
		if k in tapados:
			_duro(e, a, 0.0, 1.9, p, 1.4, 0.9, ya)
			V._later(e, 0.5, func() -> void: Telegraph.spawn(e, &"circle", R._piso(p), Vector3.FORWARD, 0.8, 0.0, ASERRIN, 1.4, true))
		else:
			_blando(e, 0.0, 1.1, 1.9, p, 1.4)
	_duro(e, a, 0.6, 2.2, at, 1.0, 0.6)

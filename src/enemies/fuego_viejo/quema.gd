extends RefCounted
## Los cuarenta golpes de las criaturas de Fuego Viejo (Tierras Calcinadas): dos por especie, uno de cerca con el cuerpo y uno
## grande, ninguno repetido. En data: "shape": &"quema", "fx": cuál. Los grandes siguen una sola regla, la del cuartel: lo que ya
## se quemó no se quema dos veces. Primero cae la marca anaranjada, que pega poco y deja ceniza gris. Después viene la roja, que
## agarra todo menos lo gris: hay que esquivar la primera y pararse donde pasó.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado y dónde está el blanco
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const CERCA := Color("ff6a2c") ## los golpes de cerca
const FLOJA := Color("ffa23c") ## la primera pasada
const BRAVA := Color("ff2a1c") ## la segunda: todo menos la ceniza
const CENIZA := Color("cfcac2") ## acá ya se quemó
const AVISO := 1.0 ## segundos que se ve la segunda antes de caer

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"topetazo_de_parrilla": _topetazo_de_parrilla(e, a, o, dir, r)
		&"latigazo_de_lona": _latigazo_de_lona(e, a, o, dir, r)
		&"mordisco_de_rosca": _mordisco_de_rosca(e, a, o, dir, r)
		&"pinza_de_jefe": _pinza_de_jefe(e, a, o, dir, r)
		&"baldazo_de_brasa": _baldazo_de_brasa(e, a, o, dir, r)
		&"planchazo": _planchazo(e, a, o, dir, r)
		&"picotazo_hirviendo": _picotazo_hirviendo(e, a, o, dir, r)
		&"paletada": _paletada(e, a, o, dir, r)
		&"fosforazo": _fosforazo(e, a, o, dir, r)
		&"cabezazo_de_ceniza": _cabezazo_de_ceniza(e, a, o, dir, r)
		&"raspada": _raspada(e, a, o, dir, r)
		&"vuelta_de_manija": _vuelta_de_manija(e, a, o, dir, r)
		&"hachazo_en_picada": _hachazo_en_picada(e, a, o, dir, r)
		&"mordida_tiznada": _mordida_tiznada(e, a, o, dir, r)
		&"cornada_de_tiraje": _cornada_de_tiraje(e, a, o, dir, r)
		&"aleteo_encendido": _aleteo_encendido(e, a, o, dir, r)
		&"salpicon_de_leche": _salpicon_de_leche(e, a, o, dir, r)
		&"lenguetazo": _lenguetazo(e, a, o, dir, r)
		&"chiflido": _chiflido(e, a, o, dir, r)
		&"golpe_de_umbral": _golpe_de_umbral(e, a, o, dir, r)
		&"vuelta_con_escalera": _vuelta_con_escalera(e, a, o, dir)
		&"nudo_corredizo": _nudo_corredizo(e, a, dir, at)
		&"tres_tapones": _tres_tapones(e, a, o, dir)
		&"rodada_del_casco": _rodada_del_casco(e, a, o, dir)
		&"pasamanos": _pasamanos(e, a, o, dir)
		&"raya_del_pantalon": _raya_del_pantalon(e, a, o, dir)
		&"pitido_de_vapor": _pitido_de_vapor(e, a, o, dir)
		&"pisotones_de_brasa": _pisotones_de_brasa(e, a, at)
		&"once_paginas": _once_paginas(e, a, dir, at)
		&"anillos_de_humo": _anillos_de_humo(e, a, at)
		&"caja_entera": _caja_entera(e, a, o, dir)
		&"tres_y_diez": _tres_y_diez(e, a, o, dir)
		&"abrir_la_puerta": _abrir_la_puerta(e, a, dir, at)
		&"pista_de_ceniza": _pista_de_ceniza(e, a, o, dir)
		&"a_todo_tiro": _a_todo_tiro(e, a, o, dir)
		&"corriente_de_aire": _corriente_de_aire(e, a, o, dir)
		&"sube_y_rebalsa": _sube_y_rebalsa(e, a, o, dir)
		&"descarga_vencida": _descarga_vencida(e, a, o, dir)
		&"ramillete_bajo": _ramillete_bajo(e, a, dir, at)
		&"medianera": _medianera(e, a, o, dir, at)

## Aviso mientras prepara. De cerca, por dónde pega; de lejos, dónde se va a armar la quema.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	match StringName(a.fx):
		&"topetazo_de_parrilla", &"planchazo", &"fosforazo", &"hachazo_en_picada", &"cornada_de_tiraje", &"lenguetazo", &"chiflido", &"golpe_de_umbral":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"mordisco_de_rosca", &"cabezazo_de_ceniza", &"mordida_tiznada", &"picotazo_hirviendo":
			return Telegraph.spawn(e, &"circle", o + dir * 1.8, dir, 1.35, 0.0, col, w)
		&"paletada": return Telegraph.spawn(e, &"circle", o + dir * reach * 0.8, dir, 1.3, 0.0, col, w)
		&"vuelta_con_escalera", &"tres_tapones", &"pitido_de_vapor", &"tres_y_diez", &"sube_y_rebalsa":
			return Telegraph.spawn(e, &"circle", o, dir, 1.8, 0.0, FLOJA, w)
		&"rodada_del_casco", &"raya_del_pantalon", &"pista_de_ceniza", &"a_todo_tiro", &"corriente_de_aire":
			return Telegraph.spawn(e, &"line", o, dir, reach, 0.5, FLOJA, w)
		&"pasamanos", &"caja_entera", &"descarga_vencida": return Telegraph.spawn(e, &"cone", o, dir, 3.5, 90.0, FLOJA, w)
	if StringName(a.get("kind", "melee")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 90.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + V._flat(to)), dir, 1.4, 0.0, FLOJA, w)


# --- La quema ---

## Los pedazos de una quema son listas: [forma, dónde, hacia dónde, largo o radio, ancho o grados]. En el aro, los dos radios.
static func _tira(at: Vector3, dir: Vector3, largo: float, ancho: float) -> Array:
	return [&"tira", at, dir, largo, ancho]

static func _gajo(at: Vector3, dir: Vector3, r: float, grados: float) -> Array:
	return [&"gajo", at, dir, r, grados]

static func _charco(at: Vector3, r: float) -> Array:
	return [&"charco", at, Vector3.ZERO, r, 0.0]

## Las `primeras` caen de a una, cada `paso` segundos desde `t1`; a los `t2` caen las `segundas`, que no tocan la ceniza.
static func _quema(e: Enemy, a: Dictionary, t1: float, paso: float, primeras: Array, t2: float, segundas: Array) -> void:
	for k in primeras.size():
		_floja(e, a, t1 + paso * k, primeras[k], t2 - t1 - paso * k + 0.15)
	V._later(e, t2 - AVISO, func() -> void: _brava(e, a, AVISO, segundas, primeras))

## La primera pasada: pega poco, y donde cayó queda gris durante `queda` segundos.
static func _floja(e: Enemy, a: Dictionary, t: float, q: Array, queda: float) -> void:
	_cae(e, a, t, FLOJA, q, 0.45, {})
	V._later(e, t, func() -> void: _tizna(e, q, queda))

## La segunda. Un instante antes de caer mira quién está parado en la ceniza y lo deja afuera.
static func _brava(e: Enemy, a: Dictionary, t: float, pedazos: Array, ceniza: Array, mult := 1.0) -> void:
	var ya := {}
	V._later(e, t - 0.05, func() -> void:
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			for z: Array in ceniza:
				if _pisa(z, V._flat(c.world_position())):
					ya[c.uid] = true)
	for q: Array in pedazos:
		_cae(e, a, t, BRAVA, q, mult, ya)

static func _cae(e: Enemy, a: Dictionary, t: float, tinte: Color, q: Array, mult: float, ya: Dictionary) -> void:
	var at: Vector3 = q[1]
	var dir: Vector3 = q[2]
	var m: float = q[3]
	var n: float = q[4]
	match q[0]:
		&"tira": R._tira(e, a, t, tinte, at, dir, m, n, mult, ya)
		&"gajo": R._gajo(e, a, t, tinte, at, dir, m, n, mult, ya)
		&"charco": R._charco(e, a, t, tinte, at, m, mult, ya)
		&"aro":
			_doce(e, q, tinte, t)
			var o := V._flat(at)
			R._moja(e, a, t, tinte, R._piso(at), mult, ya, func(p: Vector3) -> bool: return p.distance_to(o) > m - 0.2 and p.distance_to(o) < n + 0.3,
				func(p: Vector3) -> Vector3: return p - o)

## Pinta la ceniza en el piso con la misma forma de lo que se quemó.
static func _tizna(e: Enemy, q: Array, queda: float) -> void:
	var at: Vector3 = q[1]
	var m: float = q[3]
	var n: float = q[4]
	match q[0]:
		&"tira": Telegraph.spawn(e, &"line", R._piso(at), q[2], m, n, CENIZA, queda, true)
		&"gajo": Telegraph.spawn(e, &"cone", R._piso(at), q[2], m, n, CENIZA, queda, true)
		&"charco": Telegraph.spawn(e, &"circle", R._piso(at), Vector3.FORWARD, m, 0.0, CENIZA, queda, true)
		&"aro": _doce(e, q, CENIZA, queda)

## Un aro dibujado con doce tiras.
static func _doce(e: Enemy, q: Array, tinte: Color, t: float) -> void:
	var at: Vector3 = q[1]
	var r0: float = q[3]
	var r1: float = q[4]
	var medio := (r0 + r1) * 0.5
	var largo := 2.0 * medio * tan(PI / 12.0)
	for k in 12:
		var d := R._gira(Vector3.FORWARD, 30.0 * k)
		var l := C._lado(d)
		Telegraph.spawn(e, &"line", R._piso(at + d * medio - l * largo * 0.5), l, largo, r1 - r0, tinte, t, true)

## ¿`p` está parado en ese pedazo? Con un poco de changüí a favor del que llegó justo.
static func _pisa(q: Array, p: Vector3) -> bool:
	var dir: Vector3 = q[2]
	var m: float = q[3]
	var n: float = q[4]
	var d := p - V._flat(q[1])
	match q[0]:
		&"tira": return d.dot(dir) > -0.4 and d.dot(dir) < m + 0.4 and absf(d.dot(C._lado(dir))) < n * 0.5 + 0.4
		&"gajo": return d.length() < m + 0.4 and (d.length() < 0.6 or rad_to_deg(dir.angle_to(d)) < n * 0.5 + 4.0)
		&"aro": return d.length() > m - 0.4 and d.length() < n + 0.4
	return d.length() < m + 0.4


# --- De cerca: el cuerpo que le quedó a cada uno ---

## Autobomba desbocada: la parrilla por delante y, al frenar, el campanazo alrededor.
static func _topetazo_de_parrilla(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 2.0, 0.85)
	R._charco(e, a, 0.5, CERCA, o + dir * 0.6, 2.1, 0.5)

## Manguera suelta: cruza de izquierda a derecha en tres chicotazos seguidos; pega el que te encuentra.
static func _latigazo_de_lona(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		R._gajo(e, a, 0.05 + 0.15 * k, CERCA, o, R._gira(dir, 48.0 - 48.0 * k), r, 46.0, 0.95, ya)

## Hidrante guardián: cierra la quijada y después la gira, como quien aprieta una tapa.
static func _mordisco_de_rosca(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.05, CERCA, o + dir * 1.8, 1.35, 0.65)
	R._charco(e, a, 0.38, CERCA, o + dir * 1.8, 2.0, 0.55, {}, C._lado(dir))

## Casco ermitaño: una pinza por cada lado, primero la grande.
static func _pinza_de_jefe(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	R._tira(e, a, 0.05, CERCA, o + l * 0.75, dir, r, 1.4, 0.75)
	R._tira(e, a, 0.35, CERCA, o - l * 0.75, dir, r * 0.85, 1.4, 0.6)

## Cadena de baldes: vuelca el primer balde y dos carbones siguen rodando.
static func _baldazo_de_brasa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.05, CERCA, o, dir, r, 58.0, 0.8)
	for s: float in [-1.0, 1.0]:
		R._charco(e, a, 0.62, CERCA, o + dir * (r + 0.6) + C._lado(dir) * s * 1.6, 1.0, 0.5)

## Plancha de brasas: cae de plano y se desliza un tramo más, sin levantarse.
static func _planchazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	R._tira(e, a, 0.05, CERCA, o, dir, r * 0.6, 1.9, 1.0, ya)
	R._tira(e, a, 0.32, CERCA, o + dir * r * 0.6, dir, r * 0.8, 1.7, 0.8, ya)

## Pava silbadora: dos picotazos: el segundo va a donde te corriste.
static func _picotazo_hirviendo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.05, CERCA, o + dir * r * 0.65, 1.05, 0.6)
	V._later(e, 0.12, func() -> void: R._charco(e, a, 0.26, CERCA, C._ahora(e, a, o + dir * r * 0.65), 0.95, 0.6))

## Brasero zancudo: la palada cae lejos de las patas y se abre en tres carbones.
static func _paletada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var cae := o + dir * r * 0.8
	R._charco(e, a, 0.05, CERCA, cae, 1.3, 0.75)
	for k in 3:
		R._charco(e, a, 0.55, CERCA, cae + R._gira(dir, 120.0 * k + 60.0) * 2.0, 0.85, 0.4)

## Palmatoria insomne: una raya finita de punta a punta, y en la punta el fósforo que prende.
static func _fosforazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 0.8, 0.55)
	R._charco(e, a, 0.42, CERCA, o + dir * r, 1.45, 0.7)

## Toscano olvidado: se aplasta adelante y se refriega para los dos costados.
static func _cabezazo_de_ceniza(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	R._charco(e, a, 0.05, CERCA, o + dir * 1.6, 1.4, 0.95, ya)
	R._charco(e, a, 0.3, CERCA, o + dir * 1.5 - C._lado(dir) * 1.7, 1.2, 0.7, ya)
	R._charco(e, a, 0.48, CERCA, o + dir * 1.5 + C._lado(dir) * 1.7, 1.2, 0.7, ya)

## Fosforera rápida: dos rayones cruzados, uno con cada mano.
static func _raspada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var m := o + dir * r * 0.55
	for s: float in [1.0, -1.0]:
		var d := (dir - l * s).normalized()
		R._tira(e, a, 0.05 if s > 0.0 else 0.23, CERCA, m - d * r * 0.55, d, r * 1.1, 0.95, 0.55)

## Sirena a manivela: media vuelta de manija por delante y la otra media por detrás.
static func _vuelta_de_manija(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	R._gajo(e, a, 0.05, CERCA, o, dir, r, 170.0, 0.95, ya)
	R._gajo(e, a, 0.34, CERCA, o, -dir, r, 170.0, 0.8, ya)

## Pájaro hacha: el filo entra derecho y la madera se raja en dos.
static func _hachazo_en_picada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 1.0, 0.95)
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.4, CERCA, o + dir * r, R._gira(dir, 34.0 * s), r * 0.8, 0.8, 0.45)

## Dálmata de hollín: muerde y sacude: para acá, para allá.
static func _mordida_tiznada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.05, CERCA, o + dir * r * 0.6, 1.2, 0.6)
	for k in 2:
		R._charco(e, a, 0.2 + 0.16 * k, CERCA, o + dir * r * 0.6 + C._lado(dir) * (1.0 - 2.0 * k), 1.0, 0.3, {}, C._lado(dir) * (2.0 * k - 1.0))

## Caldera rinoceronte: levanta con la chimenea y después larga el tiraje.
static func _cornada_de_tiraje(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 2.3, 0.95)
	R._gajo(e, a, 0.6, CERCA, o + dir * 1.2, dir, r * 1.2, 44.0, 0.5)

## Cortina encendida: se abre entera, y las tres puntas del ruedo llegan un poco después.
static func _aleteo_encendido(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.05, CERCA, o, dir, r * 0.7, 120.0, 0.7)
	for k in 3:
		R._tira(e, a, 0.4, CERCA, o + R._gira(dir, 40.0 * k - 40.0) * r * 0.7, R._gira(dir, 40.0 * k - 40.0), r * 0.6, 0.7, 0.5)

## Olla rebalsada: tres cucharones que caen en arco, de un lado al otro.
static func _salpicon_de_leche(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		R._charco(e, a, 0.05 + 0.17 * k, CERCA, o + R._gira(dir, 38.0 - 38.0 * k) * r * 0.75, 1.15, 0.55)

## Matafuegos hormiguero: la lengua sale derecha y barre un poco antes de volver.
static func _lenguetazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	R._tira(e, a, 0.05, CERCA, o, dir, r, 0.75, 0.9, ya)
	for k in 2:
		R._tira(e, a, 0.17 + 0.12 * k, CERCA, o, R._gira(dir, -13.0 - 13.0 * k), r, 0.75, 0.8, ya)

## Cañita voladora: pasa de largo y vuelve por el mismo camino.
static func _chiflido(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 1.1, 0.7)
	R._tira(e, a, 0.5, CERCA, o + dir * r, -dir, r + 1.5, 1.1, 0.5)

## Casa Retama: abre y cierra la puerta de un golpe; después tiembla la casa entera.
static func _golpe_de_umbral(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 3.2, 0.95)
	R._charco(e, a, 0.6, CERCA, o, 3.8, 0.55)


# --- Grandes: primero la floja, después la brava ---

## Autobomba desbocada: la escalera marca tres rayos y después gira y prende todo el círculo.
static func _vuelta_con_escalera(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var q := []
	for k in 3:
		q.append(_tira(o, R._gira(dir, 50.0 * k - 50.0), 9.5, 1.7))
	_quema(e, a, 0.75, 0.12, q, 1.9, [_charco(o, 9.5)])

## Manguera suelta: tres lazadas alrededor tuyo, y después se cierra el nudo.
static func _nudo_corredizo(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var q := []
	for k in 3:
		q.append(_charco(at + R._gira(dir, 120.0 * k + 60.0) * 3.0, 1.55))
	_quema(e, a, 0.7, 0.14, q, 1.9, [_charco(at, 6.2)])

## Hidrante guardián: saltan las tapas de los costados y la del hocico; al final revienta el cuerpo.
static func _tres_tapones(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	_quema(e, a, 0.7, 0.18, [_tira(o, l, 8.0, 1.9), _tira(o, -l, 8.0, 1.9), _tira(o, dir, 8.0, 1.9)], 1.95, [_charco(o, 8.2)])

## Casco ermitaño: el casco rueda en zigzag y la calle entera se prende detrás.
static func _rodada_del_casco(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var q := []
	for k in 4:
		q.append(_charco(o + dir * (2.2 + 2.9 * k) + C._lado(dir) * (1.7 if k % 2 == 0 else -1.7), 1.5))
	_quema(e, a, 0.6, 0.18, q, 1.95, [_tira(o, dir, 13.0, 7.4)])

## Cadena de baldes: la brasa pasa de balde en balde, de un lado al otro, y el último la tira.
static func _pasamanos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var q := []
	for k in 5:
		q.append(_charco(o + R._gira(dir, 64.0 - 32.0 * k) * 5.4, 1.25))
	_quema(e, a, 0.6, 0.16, q, 1.95, [_gajo(o, dir, 9.0, 165.0)])

## Plancha de brasas: marca las dos rayas y después plancha la pierna completa.
static func _raya_del_pantalon(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	_quema(e, a, 0.75, 0.2, [_tira(o + l * 2.3, dir, 12.0, 1.4), _tira(o - l * 2.3, dir, 12.0, 1.4)], 1.9, [_tira(o, dir, 12.0, 8.4)])

## Pava silbadora: cinco silbidos finos alrededor y al final salta la tapa.
static func _pitido_de_vapor(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var q := []
	for k in 5:
		q.append(_gajo(o, R._gira(dir, 72.0 * k + 36.0), 8.0, 26.0))
	_quema(e, a, 0.75, 0.0, q, 1.9, [_charco(o, 8.3)])

## Brasero zancudo: tres pisotones que te siguen; lo único que después no arde es por donde pasaste.
static func _pisotones_de_brasa(e: Enemy, a: Dictionary, at: Vector3) -> void:
	var ceniza := []
	for k in 3:
		V._later(e, 0.02 + 0.4 * k, func() -> void:
			var q := _charco(C._ahora(e, a, at), 1.6)
			ceniza.append(q)
			_floja(e, a, 0.5, q, 1.55 - 0.4 * k))
	V._later(e, 1.05, func() -> void: _brava(e, a, 1.0, [_charco(ceniza[1][1], 7.0)], ceniza))

## Palmatoria insomne: once páginas en espiral; la llama grande no vuelve a leer las que ya leyó.
static func _once_paginas(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var q := []
	for k in 11:
		q.append(_charco(at + R._gira(dir, 137.5 * k) * (0.6 + 0.48 * k), 0.95))
	_quema(e, a, 0.5, 0.07, q, 2.0, [_charco(at, 6.6)])

## Toscano olvidado: un anillo de humo alrededor tuyo: por el anillo ya no pasa lo que viene.
static func _anillos_de_humo(e: Enemy, a: Dictionary, at: Vector3) -> void:
	_quema(e, a, 0.85, 0.0, [[&"aro", at, Vector3.ZERO, 2.6, 4.2]], 1.9, [_charco(at, 7.6)])

## Fosforera rápida: seis fósforos en abanico, y después la caja de una sola vez.
static func _caja_entera(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var q := []
	for k in 6:
		q.append(_tira(o, R._gira(dir, 45.0 - 18.0 * k), 9.0, 0.95))
	_quema(e, a, 0.6, 0.08, q, 1.95, [_gajo(o, dir, 9.6, 118.0)])

## Sirena a manivela: las agujas marcan la hora de siempre y después suena para toda la plaza.
static func _tres_y_diez(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	_quema(e, a, 0.8, 0.15, [_tira(o, R._gira(dir, -90.0), 6.0, 2.0), _tira(o, R._gira(dir, -60.0), 10.0, 1.3), _tira(o, R._gira(dir, 120.0), 10.0, 0.9)],
		2.0, [_charco(o, 10.5)])

## Pájaro hacha: dos hachazos en cruz y se viene abajo la puerta entera.
static func _abrir_la_puerta(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var q := []
	for s: float in [-1.0, 1.0]:
		var d := R._gira(dir, 45.0 * s)
		q.append(_tira(at - d * 5.0, d, 10.0, 1.4))
	_quema(e, a, 0.7, 0.32, q, 1.95, [_tira(at - dir * 4.6, dir, 9.2, 9.2)])

## Dálmata de hollín: deja las huellas marcadas; hay que volver sobre los pasos del perro.
static func _pista_de_ceniza(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var q := []
	for k in 6:
		q.append(_charco(o + dir * (1.8 + 1.7 * k) + C._lado(dir) * (0.9 if k % 2 == 0 else -0.9), 1.05))
	_quema(e, a, 0.55, 0.11, q, 1.8, [_gajo(o, dir, 11.5, 84.0)])

## Caldera rinoceronte: el tiraje quema el pasillo del medio, y después el aula completa.
static func _a_todo_tiro(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	_quema(e, a, 0.85, 0.0, [_tira(o, dir, 12.5, 2.3)], 2.0, [_tira(o, dir, 12.5, 13.0)])

## Cortina encendida: cuatro pliegues de fuego que se van alejando, y después se prende el paño.
static func _corriente_de_aire(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var q := []
	for k in 4:
		q.append(_tira(o + dir * (2.4 + 2.6 * k) - l * 4.4, l, 8.8, 1.15))
	_quema(e, a, 0.55, 0.2, q, 1.95, [_tira(o, dir, 12.0, 8.8)])

## Olla rebalsada: salpica tres veces y después rebalsa en tres subidas, cada vez más lejos.
static func _sube_y_rebalsa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var q := []
	for k in 3:
		q.append(_charco(o + R._gira(dir, 120.0 * k) * (3.0 + 2.4 * k), 1.45))
	_quema(e, a, 0.6, 0.15, q, 1.7, [_charco(o, 4.4)])
	V._later(e, 1.0, func() -> void: _brava(e, a, 1.0, [[&"aro", o, Vector3.ZERO, 4.4, 7.0]], q, 0.7))
	V._later(e, 1.3, func() -> void: _brava(e, a, 1.0, [[&"aro", o, Vector3.ZERO, 7.0, 9.6]], q, 0.7))

## Matafuegos hormiguero: la primera descarga sale para un solo lado; la segunda, para los dos.
static func _descarga_vencida(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var s := 1.0 if randf() < 0.5 else -1.0
	_quema(e, a, 0.8, 0.0, [_gajo(o, R._gira(dir, 42.0 * s), 9.0, 62.0)], 2.0, [_gajo(o, dir, 9.6, 176.0)])

## Cañita voladora: explota a la altura de la cara: ocho rayos y después la flor entera.
static func _ramillete_bajo(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var q := []
	for k in 8:
		var d := R._gira(dir, 45.0 * k + 22.5)
		q.append(_tira(at + d * 1.6, d, 4.6, 0.9))
	_quema(e, a, 0.75, 0.0, q, 1.75, [_charco(at, 6.8)])

## Casa Retama: se queman dos habitaciones en diagonal, después la casa, y al final se cae el techo sobre la puerta.
static func _medianera(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	var q := []
	for s: float in [-1.0, 1.0]:
		q.append(_tira(at + dir * (-6.0 if s < 0.0 else 0.0) + l * 3.0 * s, dir, 6.0, 5.8))
	_quema(e, a, 0.95, 0.2, q, 2.2, [_tira(at - dir * 6.0, dir, 12.0, 11.8)])
	R._charco(e, a, 3.0, CERCA, o, 4.2, 0.6)

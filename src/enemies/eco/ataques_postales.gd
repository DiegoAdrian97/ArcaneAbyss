extends RefCounted
## Los cuarenta y cuatro golpes de la Posta del Eco (Valle): dos por especie, uno de cerca que sale del cuerpo y uno grande que
## es correo, ninguno repetido. En data: "shape": &"postal", "fx": cuál.
## La regla de la zona: todo se imprime por pasadas y el papel siempre trae blancos donde pararse. El eco es la pasada que
## vuelve: repite lo impreso, lo manda de nuevo a donde estás o lo cobra al revés. Rojo es lacre fresco; verde, el eco.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco
const LACRE := Color("ff5a48")
const ECO := Color("58d6c8")

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	match StringName(a.fx):
		&"cadena": _cadena(e, a, locked)
		&"promesa": _promesa(e, a, at, dir)
		&"franqueo": _franqueo(e, a, at, dir)
		&"toque": _toque(e, a, at, dir)
		&"recorte": _recorte(e, a, at, dir)
		&"calco": _calco(e, a, locked, dir)
		&"cruces": _cruces(e, a, locked, dir)
		&"tientas": _tientas(e, a, at, dir)
		&"vuelta": _vuelta(e, a, locked)
		&"clave": _clave(e, a, dir)
		&"lectura": _lectura(e, a, at, dir)
		&"plica": _plica(e, a, at, dir)
		&"fecha": _fecha(e, a, at, dir)
		&"tachado": _tachado(e, a, locked, dir)
		&"celdas": _celdas(e, a, locked, dir)
		&"margen": _margen(e, a, at, dir)
		&"olfato": _olfato(e, a, locked, dir)
		&"rodada": _rodada(e, a, at, dir)
		&"orden": _orden(e, a, locked)
		&"fosa": _fosa(e, a, at, dir)
		&"capilar": _capilar(e, a, at, dir)
		&"vigilia": _vigilia(e, a, at, dir)
		_: _de_cerca(e, a, at, dir)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var base := e.global_position
	var dir := V._dir(e, base + to)
	var lado := C._lado(dir)
	var at := V._clamped(e, a, base + to)
	match StringName(a.fx):
		# Los grandes: el papel donde se va a imprimir.
		&"cadena": return Telegraph.spawn(e, &"circle", at, dir, 1.1, 0.0, col, w)
		&"promesa": return Telegraph.spawn(e, &"circle", at, dir, 2.6, 0.0, col, w)
		&"franqueo": return Telegraph.spawn(e, &"line", at - dir * 2.5, dir, 5.0, 5.0, col, w)
		&"toque": return Telegraph.spawn(e, &"line", base, dir, reach, 1.8, col, w)
		&"recorte": return Telegraph.spawn(e, &"line", at - lado * 3.0 - dir * 3.0, dir, 6.0, 0.7, col, w)
		&"calco": return Telegraph.spawn(e, &"line", at - dir * 2.1, dir, 4.2, 3.2, col, w)
		&"cruces": return Telegraph.spawn(e, &"line", at - dir * 3.3, dir, 6.6, 5.8, col, w)
		&"tientas": return Telegraph.spawn(e, &"line", at - lado * 3.5, lado, 7.0, 2.6, col, w)
		&"vuelta": return Telegraph.spawn(e, &"line", base, dir, reach, 0.4, col, w)
		&"clave": return Telegraph.spawn(e, &"line", base, dir, reach, 8.6, col, w)
		&"lectura": return Telegraph.spawn(e, &"line", at + dir * 2.0 - lado * 3.2, lado, 6.4, 1.6, col, w)
		&"plica": return Telegraph.spawn(e, &"line", at - lado * 2.6, lado, 5.2, 3.6, col, w)
		&"fecha": return Telegraph.spawn(e, &"line", at - lado * 3.0 - dir * 0.5, lado, 6.0, 4.5, col, w)
		&"tachado": return Telegraph.spawn(e, &"circle", at, dir, 4.2, 0.0, col, w)
		&"celdas": return Telegraph.spawn(e, &"cone", base, dir, 6.4, 56.0, col, w)
		&"margen": return Telegraph.spawn(e, &"line", at - dir * 2.0, dir, 4.0, 4.0, col, w)
		&"olfato": return Telegraph.spawn(e, &"circle", base + dir * 1.8, dir, 0.9, 0.0, col, w)
		&"rodada": return Telegraph.spawn(e, &"circle", at + lado * 2.8, dir, 3.9, 0.0, col, w)
		&"orden": return Telegraph.spawn(e, &"circle", at, dir, 1.5, 0.0, col, w)
		&"fosa": return Telegraph.spawn(e, &"line", at - dir * 1.7, dir, 3.4, 1.6, col, w)
		&"capilar": return Telegraph.spawn(e, &"line", at - dir * 3.2, dir, 6.4, 1.0, col, w)
		&"vigilia": return Telegraph.spawn(e, &"circle", at, dir, 3.8, 0.0, col, w)
		# Los de cerca: la forma del miembro que pega.
		&"lacrada": return Telegraph.spawn(e, &"line", base, dir, reach, 0.5, col, w)
		&"lamida": return Telegraph.spawn(e, &"line", base, dir, reach, 1.2, col, w)
		&"portazo": return Telegraph.spawn(e, &"line", base + dir * 2.6 - lado * 1.4, lado, 2.8, 1.0, col, w)
		&"cornada": return Telegraph.spawn(e, &"line", base, dir, reach, 2.4, col, w)
		&"sesgo": return Telegraph.spawn(e, &"line", base - lado * 2.0 + dir * 0.4, (lado * 4.0 + dir * 2.4).normalized(), 4.7, 0.8, col, w)
		&"renglon": return Telegraph.spawn(e, &"line", base + dir * 2.3 - lado * 1.9, lado, 3.8, 1.0, col, w)
		&"aletazos": return Telegraph.spawn(e, &"cone", base, dir, reach, 170.0, col, w)
		&"unas": return Telegraph.spawn(e, &"line", base, dir, reach, 3.0, col, w)
		&"pendulo": return Telegraph.spawn(e, &"cone", base, dir, 3.4, 130.0, col, w)
		&"llamador": return Telegraph.spawn(e, &"circle", base + dir * 2.0, dir, 0.9, 0.0, col, w)
		&"garras": return Telegraph.spawn(e, &"circle", base + dir * 2.8, dir, 0.8, 0.0, col, w)
		&"sobresalto": return Telegraph.spawn(e, &"circle", base, dir, 1.6, 0.0, col, w)
		&"mastica": return Telegraph.spawn(e, &"line", base + dir * 0.5, dir, reach - 0.5, 2.6, col, w)
		&"pliego": return Telegraph.spawn(e, &"circle", base, dir, reach, 0.0, col, w)
		&"alveolo": return Telegraph.spawn(e, &"circle", base + dir * 2.2, dir, 2.1, 0.0, col, w)
		&"borde": return Telegraph.spawn(e, &"line", base + dir * 0.4, dir, 3.0, 3.6, col, w)
		&"zamarreo": return Telegraph.spawn(e, &"cone", base, dir, reach, 70.0, col, w)
		&"llanta": return Telegraph.spawn(e, &"line", base, dir, reach, 1.8, col, w)
		&"frente": return Telegraph.spawn(e, &"circle", at, dir, 2.6, 0.0, col, w)
		&"palada": return Telegraph.spawn(e, &"line", base, dir, 2.6, 1.7, col, w)
		&"vuelco": return Telegraph.spawn(e, &"cone", base, dir, reach, 100.0, col, w)
		&"mecha": return Telegraph.spawn(e, &"line", base, dir, reach, 0.35, col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.4, 0.0, col, w)


# --- Con qué se imprime ---

## Un sello redondo de radio `r` que cae a los `t` segundos; con `queda`, el lacre sigue quemando ese rato.
static func _estampa(e: Enemy, a: Dictionary, at: Vector3, t: float, mult: float, r: float, queda := 0.0) -> void:
	C._area(e, a, at, t, mult, {"radius": r, "linger": queda, "tick": 0.6})

## Un trazo recto de `de` a `hasta`: se ve marcado durante `t` segundos y después pega en todo el largo.
static func _trazo(e: Enemy, a: Dictionary, de: Vector3, hasta: Vector3, ancho: float, t: float, mult: float, col := LACRE) -> void:
	var largo := V._flat(hasta - de).length()
	var dir := V._flat(hasta - de).normalized()
	Telegraph.spawn(e, &"line", de, dir, largo, ancho, col, t, true)
	V._later(e, t, func() -> void:
		for k in 3:
			EnemyFx.burst(e, de + dir * largo * (0.2 + 0.3 * k) + Vector3.UP * 0.2, EnemyFx.color(StringName(a.element)), 8, 3.0)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - de
			var x := d.dot(dir)
			if x >= 0.0 and x <= largo and absf(d.dot(C._lado(dir))) <= ancho * 0.5 and absf(d.y) < 2.4:
				EnemyAttacks.strike(e, a, c, mult))

## Una tajada de `grados` alrededor de `centro`.
static func _tajada(e: Enemy, a: Dictionary, centro: Vector3, dir: Vector3, r: float, grados: float, t: float, mult: float) -> void:
	Telegraph.spawn(e, &"cone", centro, dir, r, grados, LACRE, t, true)
	V._later(e, t, func() -> void:
		EnemyFx.burst(e, centro + dir * r * 0.6 + Vector3.UP * 0.4, EnemyFx.color(StringName(a.element)), 14, 4.0)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - centro
			var plano := V._flat(d)
			if plano.length() <= r and absf(d.y) < 2.4 and (plano.length() < 0.4 or rad_to_deg(dir.angle_to(plano)) <= grados * 0.5):
				EnemyAttacks.strike(e, a, c, mult))

## El punto que queda a `r` metros de `at`, girando `grados` desde `dir`.
static func _punto(at: Vector3, dir: Vector3, grados: float, r: float) -> Vector3:
	return at + dir.rotated(Vector3.UP, deg_to_rad(grados)) * r


# --- Los veintidós grandes ---

## Avispón: carta en cadena. Una te cae encima, las dos copias a tus costados y las cuatro siguientes en las esquinas: hay que
## correrse de la primera y quedarse quieto en las otras.
static func _cadena(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 3:
		V._later(e, 0.75 * k, func() -> void:
			var en := C._ahora(e, a, locked)
			var rumbo := V._dir(e, en)
			for i in 1 << k:
				var donde := en if k == 0 else _punto(en, rumbo, 90.0 / k + (180.0 / k) * i, 1.5 + 0.35 * k)
				EnemyAttacks.beam_visual(e, e.cast_point(), donde + Vector3.UP * 0.3, StringName(a.element), 0.03)
				_estampa(e, a, donde, 0.55, 0.8, 1.05))

## Babosa: tres gotas alrededor tuyo que quedan pegadas; los hilos de miel se tensan de gota a gota y al final se cobra el medio.
static func _promesa(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 3:
		var gota := _punto(at, dir, 120.0 * k, 2.6)
		_estampa(e, a, gota, 0.4 + 0.2 * k, 0.5, 0.95, 1.6)
		_trazo(e, a, gota, _punto(at, dir, 120.0 * (k + 1), 2.6), 0.7, 1.4 + 0.25 * k, 0.6)
	C._area(e, a, at, 2.4, 0.9, {"radius": 1.4, "pull": 4.0})

## Caracol: una plancha de nueve estampillas. Una quedó sin franquear: es el blanco donde pararse, hasta que pasa a cobrarla.
static func _franqueo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var impaga := randi() % 9
	for k in 9:
		var donde := at + C._lado(dir) * 1.75 * (k % 3 - 1) + dir * 1.75 * (k / 3 - 1)
		if k == impaga:
			Telegraph.spawn(e, &"circle", donde, dir, 0.85, 0.0, ECO, 0.8, true)
			V._later(e, 0.95, func() -> void: _estampa(e, a, donde, 0.75, 1.1, 1.15))
		else:
			_estampa(e, a, donde, 0.8, 0.8, 0.9)

## Ciervo: seis campanillas en ronda suenan de a dos, enfrentadas. Cuando sonaron todas sale la diligencia, por el medio.
static func _toque(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 3:
		for s: float in [0.0, 180.0]:
			_estampa(e, a, _punto(at, dir, 30.0 + 60.0 * k + s, 2.7), 0.4 + 0.38 * k, 0.6, 1.25)
	var sale := e.global_position
	_trazo(e, a, sale, sale + dir * (float(a.range) + 3.0), 2.0, 1.75, 1.1)

## Cizalla: siete cortes rectos en caracol, cada uno a escuadra del anterior. El papel que queda en el medio es cada vez menos.
static func _recorte(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var lado := C._lado(dir)
	var esquina := at - lado * 3.0 - dir * 3.0
	for k in 7:
		var sigue: Vector3 = esquina + [dir, lado, -dir, -lado][k % 4] * [6.0, 6.0, 6.0, 4.4, 4.4, 2.8, 2.8][k]
		_trazo(e, a, esquina, sigue, 0.7, 0.35 + 0.24 * k, 0.6)
		esquina = sigue
	_estampa(e, a, at, 2.4, 0.8, 1.2)

## Copista: escribe una E y el carbónico la repite donde estés ahora. Entre palito y palito se puede leer parado, y cada copia
## sale más pálida.
static func _calco(e: Enemy, a: Dictionary, locked: Vector3, dir: Vector3) -> void:
	var lado := C._lado(dir)
	for k in 3:
		V._later(e, 0.85 * k, func() -> void:
			var en := C._ahora(e, a, locked)
			var pega := 0.85 - 0.18 * k
			var col := LACRE if k == 0 else ECO
			_trazo(e, a, en - lado * 1.4 - dir * 2.1, en - lado * 1.4 + dir * 2.1, 0.75, 0.6, pega, col)
			for f: float in [-1.75, 0.0, 1.75]:
				_trazo(e, a, en - lado * 1.0 + dir * f, en + lado * 1.6 + dir * f, 0.7, 0.6, pega, col))

## Corneja: planta cuatro cruces, primero el palo y después el travesaño, y a la quinta le busca nombre: va donde estés.
static func _cruces(e: Enemy, a: Dictionary, locked: Vector3, dir: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	for k in 5:
		V._later(e, 0.32 * k + (0.3 if k == 4 else 0.0), func() -> void:
			var pie := C._ahora(e, a, locked) if k == 4 else _punto(at, dir, [45.0, 225.0, 135.0, 315.0][k], 2.7)
			var alto := 1.9 if k == 4 else 1.3
			_trazo(e, a, pie - dir * alto, pie + dir * alto, 0.75, 0.5, 0.9 if k == 4 else 0.55)
			_trazo(e, a, _punto(pie + dir * 0.45, dir, 90.0, alto * 0.75), _punto(pie + dir * 0.45, dir, -90.0, alto * 0.75), 0.7, 0.75, 0.9 if k == 4 else 0.55))

## Escribano: firma a lo ancho, letra por letra, y entre palabra y palabra deja un espacio. Al final subraya.
static func _tientas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var lado := C._lado(dir)
	for k in 9:
		if k == 2 or k == 6:
			continue
		var letra := at + lado * 0.85 * (k - 4)
		_trazo(e, a, letra - dir * 1.0, letra + dir * (1.0 + 0.9 * (k % 2)), 0.6, 0.4 + 0.15 * k, 0.65)
	_trazo(e, a, at - dir * 1.7 - lado * 3.8, at - dir * 1.7 + lado * 3.8, 0.9, 2.15, 0.9)

## Galgo: ata el hilo a tus pasos mientras te movés y después lo recoge al revés, del último al primero: no vuelvas por donde viniste.
static func _vuelta(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var pasos: Array[Vector3] = []
	for k in 7:
		V._later(e, 0.2 * k, func() -> void:
			var pie := C._ahora(e, a, locked)
			if pasos.is_empty() or pasos[-1].distance_to(pie) > 0.8:
				pasos.append(pie)
				Telegraph.spawn(e, &"circle", pie, Vector3.FORWARD, 0.35, 0.0, ECO, 1.4 - 0.2 * k, true))
	V._later(e, 1.4, func() -> void:
		for k in pasos.size():
			_estampa(e, a, pasos[pasos.size() - 1 - k], 0.35 + 0.17 * k, 0.55, 1.0)
		EnemyAttacks.beam_visual(e, e.cast_point(), pasos[0] + Vector3.UP * 0.3, StringName(a.element), 0.04))

## Grillo: el piso es un teclado de siete teclas y toca la contraseña, tres y dos. La repite igual, más rápido: hay que aprenderla.
static func _clave(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var base := e.global_position
	for vez in 2:
		for k in 5:
			var tecla: Vector3 = base + C._lado(dir) * 1.25 * ([1, 4, 2, 5, 3][k] - 3)
			_trazo(e, a, tecla, tecla + dir * float(a.range), 1.15, 0.45 + [0.0, 0.36, 0.72, 1.2, 1.44][k] * (1.0 - 0.35 * vez) + 1.9 * vez, 0.65, ECO if vez == 1 else LACRE)

## Lechuza: lee con los dos ojos a la vez, tres renglones de izquierda a derecha, empezando por el de más lejos.
static func _lectura(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 9:
		var mira := at + dir * 2.0 * (1 - k / 3) + C._lado(dir) * 2.2 * (k % 3 - 1)
		for s: float in [-0.6, 0.6]:
			_estampa(e, a, mira + C._lado(dir) * s, 0.4 + 0.18 * k + 0.2 * (k / 3), 0.5, 0.85)

## Liebre: dibuja un sobre con vos adentro. Los bordes, las dos solapas que bajan al medio y, cuando se juntan, el sello.
static func _plica(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var x := C._lado(dir) * 2.6
	var y := dir * 1.8
	_trazo(e, a, at - x - y, at + x - y, 0.6, 0.35, 0.6)
	for s: float in [-1.0, 1.0]:
		_trazo(e, a, at + x * s - y, at + x * s + y, 0.6, 0.6, 0.6)
		_trazo(e, a, at + x * s + y, at - y * 0.1, 0.7, 1.2, 0.7)
	_trazo(e, a, at - x + y, at + x + y, 0.6, 0.85, 0.6)
	_estampa(e, a, at - y * 0.1, 1.65, 0.9, 1.0)

## Mordaza: arma seis tipos a la vista, uno por uno, y como imprime al revés el último que puso es el primero que cae.
static func _fecha(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 6:
		var tipo := at + C._lado(dir) * 2.05 * (k % 3 - 1) + dir * (0.65 - 2.3 * (k / 3))
		V._later(e, 0.14 * k, func() -> void: _trazo(e, a, tipo - dir * 1.05, tipo + dir * 1.05, 1.9, 1.95 - 0.36 * k, 0.8))

## Notario: tacha cuatro veces tu renglón, cada vez desde otra hoja del padrón, y donde termina cada tachadura despierta un nombre.
static func _tachado(e: Enemy, a: Dictionary, locked: Vector3, dir: Vector3) -> void:
	for k in 4:
		V._later(e, 0.6 * k, func() -> void:
			var en := C._ahora(e, a, locked)
			var fin := _punto(en, dir, 110.0 * k + 90.0, 4.2)
			_trazo(e, a, _punto(en, dir, 110.0 * k - 90.0, 4.2), fin, 0.9, 0.6, 0.85)
			V._later(e, 3.0 - 0.6 * k, func() -> void: _estampa(e, a, fin, 0.7, 0.9, 1.6)))

## Panalero: el panal crece hacia vos en tres hileras de celdas llenas, y la reina busca una vacía: la que estés pisando.
static func _celdas(e: Enemy, a: Dictionary, locked: Vector3, dir: Vector3) -> void:
	for f in 3:
		for i in f + 1:
			_estampa(e, a, e.global_position + dir * (1.9 + 1.6 * f) + C._lado(dir) * 1.85 * (i - f * 0.5), 0.3 + 0.3 * f, 0.55, 0.9, 1.8)
	V._later(e, 1.4, func() -> void: _estampa(e, a, C._ahora(e, a, locked), 0.85, 1.15, 1.9))

## Polilla: primero revienta el texto, renglón por renglón, y sólo el margen es seguro. Después se come el margen.
static func _margen(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var lado := C._lado(dir)
	for k in 5:
		_trazo(e, a, at + dir * 0.8 * (2 - k) - lado * 1.9, at + dir * 0.8 * (2 - k) + lado * (1.9 - 1.1 * (k % 2)), 0.75, 0.4 + 0.12 * k, 0.65)
	for k in 4:
		var borde := dir.rotated(Vector3.UP, PI * 0.5 * k)
		_trazo(e, a, at + borde * 2.75 - C._lado(borde) * 3.4, at + borde * 2.75 + C._lado(borde) * 3.4, 1.3, 1.8, 0.9)

## Rastreador: la cera va por el piso detrás de tu olor. No dobla cerrado: se la pierde con un quiebre, no corriendo derecho.
static func _olfato(e: Enemy, a: Dictionary, locked: Vector3, dir: Vector3) -> void:
	var rastro: Array[Vector3] = [e.global_position + dir * 0.8, dir] # dónde está y hacia dónde va
	for k in 11:
		V._later(e, 0.2 * k, func() -> void:
			var quiere := V._flat(C._ahora(e, a, locked) - rastro[0])
			rastro[1] = rastro[1].rotated(Vector3.UP, clampf(rastro[1].signed_angle_to(quiere, Vector3.UP), -0.45, 0.45))
			rastro[0] += rastro[1] * 1.15
			_estampa(e, a, rastro[0], 0.35, 0.4, 0.85, 1.2))

## Rueda: da la vuelta a un mojón que está al lado tuyo y deja las dos huellas del carro. Entre huella y huella se pasa.
static func _rodada(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var lado := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	var mojon := at + lado * 2.8
	for k in 11:
		for r: float in [1.75, 3.75]:
			_estampa(e, a, _punto(mojon, -lado, -60.0 + 34.0 * k, r), 0.4 + 0.16 * k, 0.55, 0.7 if r < 2.0 else 0.95)

## Sello: orden acumulada. Cada vez que cae sobre vos vuelven a caer, a la vez, todas las anteriores.
static func _orden(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var marcas: Array[Vector3] = []
	for k in 4:
		V._later(e, 0.8 * k, func() -> void:
			var nueva := C._ahora(e, a, locked)
			for vieja in marcas:
				if vieja.distance_to(nueva) > 1.5: # las que se encimarían con la nueva no suman
					_estampa(e, a, vieja, 0.6, 0.5, 1.5)
			marcas.append(nueva)
			_estampa(e, a, nueva, 0.6, 0.8, 1.5))

## Sepulturero: cava a tus pies y la fosa tira para adentro; las paladas van cayendo a un costado y al final vuelven todas a taparla.
static func _fosa(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	C._area(e, a, at, 0.35, 0.15, {"radius": 3.2, "pull": 6.0})
	_trazo(e, a, at - dir * 1.7, at + dir * 1.7, 1.6, 1.2, 1.0)
	for k in 3:
		var largo := dir * 1.25 * (k - 1)
		_estampa(e, a, at + C._lado(dir) * 2.5 + largo, 0.45 + 0.22 * k, 0.5, 0.95)
		_estampa(e, a, at + largo, 1.9 + 0.12 * k, 0.5, 1.15)

## Tintero: una mancha de papel doblado. Lo que sale de un lado sale igual del otro; el doblez queda limpio hasta que chorrea.
static func _capilar(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var lado := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	for k in 4:
		for vez in 2:
			_estampa(e, a, at + dir * [-2.0, -0.5, 1.0, 2.5][k] + lado * [1.35, 2.2, 1.5, 2.1][k] * (1 - 2 * vez), 0.4 + 0.16 * k + 0.95 * vez, 0.65, [0.8, 1.25, 0.9, 1.1][k])
	_trazo(e, a, at - dir * 3.2, at + dir * 3.2, 1.1, 2.4, 1.0)

## Velón: cinco velas en ronda y el humo va de una a otra salteando: queda una estrella dibujada y el medio limpio, hasta que lo apaga.
static func _vigilia(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 5:
		_estampa(e, a, _punto(at, dir, 72.0 * k, 3.8), 0.35, 0.4, 0.6, 1.6)
		_trazo(e, a, _punto(at, dir, 144.0 * k, 3.8), _punto(at, dir, 144.0 * (k + 1), 3.8), 0.8, 0.6 + 0.28 * k, 0.65, ECO)
	_estampa(e, a, at, 2.45, 1.0, 1.5)


# --- Los veintidós de cerca ---

static func _de_cerca(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var lado := C._lado(dir)
	var base := e.global_position
	var reach := float(a.get("range", 3.0))
	match StringName(a.fx):
		&"lacrada": # el aguijón apenas pincha; lo que duele es la gota de lacre que se aplasta después
			_estampa(e, a, at, 0.05, 0.35, 0.5)
			_estampa(e, a, at, 0.55, 0.75, 1.3)
		&"lamida": # la baba sale en lengüetazo y se queda pegada: volver por ahí cuesta
			for k in 4:
				_estampa(e, a, base + dir * (0.9 + 0.75 * k), 0.05 + 0.08 * k, 0.45, 0.65, 1.8)
		&"portazo": # la tapa cae adelante y se cierra contra la caja: la segunda pega más cerca que la primera
			_trazo(e, a, base + dir * 2.7 - lado * 1.4, base + dir * 2.7 + lado * 1.4, 1.1, 0.06, 0.6)
			_trazo(e, a, base + dir * 1.3 - lado * 1.4, base + dir * 1.3 + lado * 1.4, 1.3, 0.5, 0.8)
		&"cornada": # un asta por lado; el que se queda en el medio se salva de las puntas pero no del cabezazo
			for s: float in [-0.95, 0.95]:
				_trazo(e, a, base + lado * s, base + lado * s + dir * reach, 0.8, 0.06, 0.8)
			C._area(e, a, base + dir * 1.9, 0.55, 0.6, {"radius": 0.95, "knockback": 6.0})
		&"sesgo": # un solo corte en diagonal, y el recorte que se desprende cae del lado de afuera
			_trazo(e, a, base - lado * 2.0 + dir * 0.4, base + lado * 2.0 + dir * 2.8, 0.8, 0.05, 0.9)
			_estampa(e, a, base - lado * 0.7 + dir * 2.7, 0.5, 0.5, 0.9)
		&"renglon": # teclea cinco letras de izquierda a derecha y vuelve el carro de un saque
			for k in 5:
				_estampa(e, a, base + dir * 2.3 + lado * 0.8 * (k - 2), 0.05 + 0.12 * k, 0.4, 0.55)
			_trazo(e, a, base + dir * 2.3 + lado * 2.1, base + dir * 2.3 - lado * 2.1, 1.0, 0.95, 0.7)
		&"aletazos": # un ala por lado y, por el claro que dejan, el pico
			for s: float in [-1.0, 1.0]:
				_tajada(e, a, base, dir.rotated(Vector3.UP, s * 0.95), 2.8, 65.0, 0.06, 0.6)
			_trazo(e, a, base, base + dir * reach, 0.7, 0.5, 0.85)
		&"unas": # cuatro uñas en paralelo: entre una y otra cabe uno de perfil, pero la pluma entra por el medio
			for k in 4:
				_trazo(e, a, base + lado * (k - 1.5), base + lado * (k - 1.5) + dir * (reach - 0.4 * absf(k - 1.5)), 0.4, 0.05, 0.6)
			_trazo(e, a, base, base + dir * reach, 0.45, 0.45, 0.7)
		&"pendulo": # el carretel cuelga del hilo y barre en arco: va entero y vuelve hasta la mitad
			for k in 8:
				_estampa(e, a, _punto(base, dir, 56.0 - 28.0 * (k if k < 5 else 8 - k), 2.5), 0.05 + 0.1 * k, 0.4, 0.65)
		&"llamador": # golpea la puerta con las patas de atrás: dos seguidas, y la tercera se hace esperar
			for k in 3:
				C._area(e, a, base + dir * 2.0, [0.05, 0.25, 0.85][k], [0.35, 0.35, 0.9][k], {"radius": 0.8 + 0.25 * k, "knockback": 3.0 * k})
		&"garras": # las dos garras entran abiertas y se cierran en la punta, donde levantan
			for s: float in [-1.7, 1.7]:
				_trazo(e, a, base + dir * 0.6 + lado * s, base + dir * 2.8, 0.6, 0.06, 0.6)
			C._area(e, a, base + dir * 2.8, 0.45, 0.6, {"radius": 0.8, "knockback": 4.0})
		&"sobresalto": # patalea en el lugar para sacarte de encima y recién ahí salta derecho
			_estampa(e, a, base, 0.05, 0.55, 1.6)
			_trazo(e, a, base + dir * 1.4, base + dir * (1.4 + reach), 0.7, 0.45, 0.75)
		&"mastica": # muerde con las muelas de un lado, con las del otro, y después con todas
			for k in 3:
				var corre: Vector3 = lado * [-0.7, 0.7, 0.0][k]
				_trazo(e, a, base + dir * 0.5 + corre, base + dir * reach + corre, 1.2 if k < 2 else 2.4, 0.05 + 0.3 * k, 0.45 + 0.15 * k)
		&"pliego": # da vuelta la hoja: media vuelta de un lado, y la otra mitad cuando la pasa
			for k in 2:
				_tajada(e, a, base, lado * (1.0 - 2.0 * k), reach, 196.0 - 20.0 * k, 0.08 + 0.55 * k, 0.8)
		&"alveolo": # el puño deja la celda del medio, y las seis de alrededor se marcan solas
			_estampa(e, a, base + dir * 2.2, 0.05, 0.8, 0.95)
			for k in 6:
				_estampa(e, a, _punto(base + dir * 2.2, dir, 60.0 * k, 1.6), 0.5, 0.45, 0.7)
		&"borde": # se come los tres bordes de la hoja y te deja en el blanco
			for s: float in [-1.5, 1.5]:
				_trazo(e, a, base + lado * s + dir * 0.2, base + lado * s + dir * 3.4, 0.7, 0.05, 0.7)
			_trazo(e, a, base + dir * 3.2 - lado * 1.8, base + dir * 3.2 + lado * 1.8, 0.8, 0.3, 0.7)
		&"zamarreo": # agarra, sacude para los dos lados y suelta donde quedaste
			for k in 3:
				C._area(e, a, base + dir * 1.7 + lado * [-0.8, 0.8, 0.0][k], 0.05 + 0.2 * k, 0.4, {"radius": 0.85, "pull": 2.0 if k < 2 else 0.0})
		&"llanta": # los dientes de la llanta van marcando el camino, uno sí y uno no
			for k in 4:
				_trazo(e, a, base + dir * (0.9 + 1.0 * k) - lado * 0.9, base + dir * (0.9 + 1.0 * k) + lado * 0.9, 0.5, 0.05 + 0.13 * k, 0.6)
		&"frente": # el sello cae sobre la frente y el canto marca el aro; entre los dos queda lo que no llega a tocar
			_estampa(e, a, at, 0.06, 1.0, 1.0)
			for k in 8:
				_estampa(e, a, _punto(at, dir, 45.0 * k, 2.3), 0.35, 0.4, 0.55)
		&"palada": # un planazo de frente y la tierra que venía en la pala vuela más lejos
			_trazo(e, a, base, base + dir * 2.6, 1.7, 0.06, 0.85)
			for k in 3:
				_estampa(e, a, _punto(base, dir, 16.0 * (k - 1), 3.9), 0.5, 0.45, 0.6)
		&"vuelco": # se inclina y la tinta corre en curva: cada mancha es más grande que la anterior
			for k in 4:
				_estampa(e, a, _punto(base, dir, 48.0 - 32.0 * k, 1.5 + 0.45 * k), 0.05 + 0.13 * k, 0.45, 0.45 + 0.17 * k, 1.0)
		&"mecha": # prende el pabilo en el piso: la chispa corre hasta vos y ahí revienta
			for k in 5:
				_estampa(e, a, base.lerp(at, 0.2 * (k + 1)), 0.05 + 0.09 * k, 0.3, 0.35)
			_estampa(e, a, at, 0.8, 0.85, 1.35)

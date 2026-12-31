extends RefCounted
## Los cuarenta golpes del Batán de la Niebla: dos por especie y ninguno repetido. En data: "shape": &"recuerdo", "fx": cuál.
## Los grandes tienen memoria: anotan unas pocas pisadas del blanco (celestes) y se las devuelven, cada especie a su manera.
## Los de cerca salen del cuerpo. En todos, celeste es recuerdo o reparo, y el color del elemento es lo que duele.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar charcos y sacar el costado
const HILO := Color("bcffef")

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var cobrado := {} ## uid -> cuántas veces le pegó este mismo recuerdo
	match StringName(a.fx):
		# Los que devuelven los pasos: cuántas pisadas anota cada uno, y cada cuánto.
		&"alfileres": _recordar(e, a, locked, 4, 0.24, _alfileres.bind(cobrado))
		&"filo_tendido": _recordar(e, a, locked, 4, 0.22, _filo_tendido.bind(cobrado))
		&"balido": _recordar(e, a, locked, 4, 0.26, _balido.bind(cobrado))
		&"compartimentos": _recordar(e, a, locked, 4, 0.3, _compartimentos.bind(cobrado))
		&"nudo": _recordar(e, a, locked, 5, 0.22, _nudo.bind(cobrado))
		&"repique": _recordar(e, a, locked, 4, 0.32, _repique.bind(cobrado))
		&"firma": _recordar(e, a, locked, 5, 0.2, _firma.bind(cobrado))
		&"bandada": _recordar(e, a, locked, 4, 0.24, _bandada)
		&"sombra": _sombra(e, a, locked, cobrado)
		&"trama": _recordar(e, a, locked, 4, 0.24, _trama.bind(cobrado))
		&"retorcida": _recordar(e, a, locked, 4, 0.22, _retorcida.bind(cobrado))
		&"excentrica": _recordar(e, a, locked, 3, 0.28, _excentrica.bind(cobrado))
		&"luto": _recordar(e, a, locked, 3, 0.42, _luto.bind(cobrado))
		&"batan": _recordar(e, a, locked, 4, 0.26, _batan.bind(cobrado))
		&"mecha": _recordar(e, a, locked, 5, 0.2, _mecha.bind(cobrado))
		&"pompas": _recordar(e, a, locked, 5, 0.24, _pompas.bind(cobrado))
		&"dedos": _recordar(e, a, locked, 3, 0.3, _dedos.bind(cobrado))
		&"tintura": _recordar(e, a, locked, 5, 0.26, _tintura)
		&"copa": _recordar(e, a, locked, 3, 0.36, _copa.bind(cobrado))
		&"tijera": _recordar(e, a, locked, 4, 0.2, _tijera.bind(cobrado))
		_: _de_cerca(e, a, locked, cobrado)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var dir := V._flat(to)
	var base := e.global_position
	var at := _alcance(e, a, base + to)
	match StringName(a.fx):
		# Los grandes: desde dónde empieza a acordarse.
		&"alfileres": return Telegraph.spawn(e, &"circle", base, dir, 2.2, 0.0, col, w)
		&"filo_tendido": return Telegraph.spawn(e, &"line", base, dir, reach, 0.4, HILO, w)
		&"balido": return Telegraph.spawn(e, &"cone", base, dir, 4.5, 60.0, HILO, w)
		&"compartimentos": return Telegraph.spawn(e, &"line", at - dir.normalized() * 1.2, dir, 2.4, 2.4, HILO, w)
		&"nudo": return Telegraph.spawn(e, &"circle", at, dir, 2.6, 0.0, HILO, w)
		&"repique": return Telegraph.spawn(e, &"circle", base, dir, 3.4, 0.0, HILO, w)
		&"firma": return Telegraph.spawn(e, &"line", base, dir, 3.0, 1.1, HILO, w)
		&"bandada": return Telegraph.spawn(e, &"cone", base, dir, reach, 24.0, HILO, w)
		&"sombra": return Telegraph.spawn(e, &"circle", at, dir, 1.15, 0.0, Color("6a5a9c"), w)
		&"trama": return Telegraph.spawn(e, &"line", base, dir, reach, 7.8, HILO, w)
		&"retorcida": return Telegraph.spawn(e, &"line", base, dir, reach, 2.4, HILO, w)
		&"excentrica": return Telegraph.spawn(e, &"circle", at, dir, 0.9, 0.0, col, w)
		&"luto": return Telegraph.spawn(e, &"cone", base, dir, reach, 40.0, Color("6a5a9c"), w)
		&"batan": return Telegraph.spawn(e, &"circle", at, dir, 1.5, 0.0, HILO, w)
		&"mecha": return Telegraph.spawn(e, &"line", base, dir, reach, 0.7, col, w)
		&"pompas": return Telegraph.spawn(e, &"circle", at, dir, 0.7, 0.0, HILO, w)
		&"dedos": return Telegraph.spawn(e, &"line", base, dir, 3.6, 2.2, HILO, w)
		&"tintura": return Telegraph.spawn(e, &"cone", base, dir, reach, 34.0, col, w)
		&"copa": return Telegraph.spawn(e, &"circle", at, dir, 1.9, 0.0, HILO, w)
		&"tijera": return Telegraph.spawn(e, &"cone", base, dir, reach, 50.0, HILO, w)
		# Los de cerca: la forma de lo que pega primero.
		&"acerico": return Telegraph.spawn(e, &"circle", base, dir, reach, 0.0, col, w)
		&"muesca": return Telegraph.spawn(e, &"cone", base, dir, reach, 290.0, col, w)
		&"topeton": return Telegraph.spawn(e, &"line", base, dir, reach, 1.3, col, w)
		&"tapa": return Telegraph.spawn(e, &"line", base, dir, 2.8, 2.2, col, w)
		&"mecedora": return Telegraph.spawn(e, &"circle", base, dir, 1.8, 0.0, col, w)
		&"labio": return Telegraph.spawn(e, &"circle", at, dir, 2.3, 0.0, col, w)
		&"flecos": return Telegraph.spawn(e, &"cone", base, dir, 3.6, 116.0, col, w)
		&"lazada": return Telegraph.spawn(e, &"line", base, dir, reach, 3.6, col, w)
		&"espiral": return Telegraph.spawn(e, &"circle", base, dir, 1.7, 0.0, col, w)
		&"ida_vuelta": return Telegraph.spawn(e, &"line", base, dir, reach, 3.0, col, w)
		&"paletazo": return Telegraph.spawn(e, &"line", base, dir, 3.0, 1.7, col, w)
		&"salto_eje": return Telegraph.spawn(e, &"cone", base, dir, 2.6, 104.0, col, w)
		&"abrazo": return Telegraph.spawn(e, &"cone", base, dir, reach, 236.0, col, w)
		&"compresion": return Telegraph.spawn(e, &"circle", at, dir, 1.7, 0.0, col, w)
		&"vuelta_ascua": return Telegraph.spawn(e, &"circle", at, dir, 1.0, 0.0, HILO, w)
		&"patinada": return Telegraph.spawn(e, &"line", base, dir, reach, 3.0, col, w)
		&"talon": return Telegraph.spawn(e, &"line", base, dir, 2.4, 1.8, col, w)
		&"lengua": return Telegraph.spawn(e, &"line", base, dir, reach, 0.7, col, w)
		&"visera": return Telegraph.spawn(e, &"cone", base, dir, reach, 160.0, col, w)
		&"pellizco": return Telegraph.spawn(e, &"line", base, dir, reach, 2.2, col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.25, 0.0, col, w)


# --- La memoria ---

## Un lugar llevado al alcance de la criatura, a la altura del suelo donde estaba.
static func _alcance(e: Enemy, a: Dictionary, at: Vector3) -> Vector3:
	var p := V._clamped(e, a, at)
	return Vector3(p.x, at.y, p.z)

## Dónde pisa ahora el blanco; si ya no está, donde se lo vio por última vez.
static func _ahora(e: Enemy, a: Dictionary, antes: Vector3) -> Vector3:
	return _alcance(e, a, e.target.world_position() if is_instance_valid(e.target) else antes)

## Anota `n` pisadas, una cada `cada` segundos (la primera es donde estaba al apuntar), y se las pasa a `luego(e, a, pisadas)`.
## La lista vive lo que dura el golpe y nunca tiene más de `n`; quien se aleja de más queda anotado en el borde del recuerdo.
static func _recordar(e: Enemy, a: Dictionary, locked: Vector3, n: int, cada: float, luego: Callable) -> void:
	var pisadas: Array[Vector3] = [_alcance(e, a, locked)]
	var t := e.create_tween()
	for i in n - 1:
		t.tween_interval(cada)
		t.tween_callback(_anotar.bind(e, a, pisadas))
	t.tween_callback(func() -> void:
		if not e.is_dead():
			luego.call(e, a, pisadas))

static func _anotar(e: Enemy, a: Dictionary, pisadas: Array[Vector3]) -> void:
	if e.is_dead():
		return
	var previa: Vector3 = pisadas.back()
	var p := pisadas[0] + (_ahora(e, a, previa) - pisadas[0]).limit_length(float(a.range) * 0.52)
	pisadas.append(p)
	EnemyFx.burst(e, p + Vector3.UP * 0.19, HILO, 7, 1.3)
	EnemyAttacks.beam_visual(e, previa + Vector3.UP * 0.12, p + Vector3.UP * 0.12, &"arcano", 0.022)

## Para dónde iba: de la primera a la última pisada; si no se movió, hacia donde mira la criatura.
static func _rumbo(e: Enemy, h: Array[Vector3]) -> Vector3:
	var d := V._flat(h[h.size() - 1] - h[0])
	return d.normalized() if d.length() > 0.5 else V._dir(e, h[0])

static func _medio(h: Array[Vector3]) -> Vector3:
	var suma := Vector3.ZERO
	for p in h:
		suma += p
	return suma / h.size()


# --- Con qué pega ---

## Un mismo recuerdo pega dos veces como mucho, aunque se le crucen cuatro pisadas encima.
static func _pegar(e: Enemy, a: Dictionary, mult: float, cobrado: Dictionary, adentro: Callable) -> void:
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var veces := int(cobrado.get(c.uid, 0))
		if veces < 2 and adentro.call(c.world_position()):
			cobrado[c.uid] = veces + 1
			EnemyAttacks.strike(e, a, c, mult)

static func _color(a: Dictionary) -> Color:
	return EnemyFx.color(StringName(a.element))

## Redondel de radio `r` que cae en `at` a los `espera` segundos (0 = ya).
static func _disco(e: Enemy, a: Dictionary, at: Vector3, r: float, espera: float, mult: float, cobrado: Dictionary) -> void:
	_ronda(e, a, at, 0.0, r, espera, mult, cobrado)

## Lo mismo, hueco: el que está a menos de `r0` del centro se salva, y se marca celeste.
static func _ronda(e: Enemy, a: Dictionary, at: Vector3, r0: float, r1: float, espera: float, mult: float, cobrado: Dictionary) -> void:
	var cae := func() -> void:
		if r0 <= 0.0:
			EnemyFx.burst(e, at + Vector3.UP * 0.2, _color(a), 14, 3.6)
		else:
			for k in 6:
				EnemyFx.burst(e, _vuelta(at, TAU * k / 6.0, (r0 + r1) * 0.5) + Vector3.UP * 0.2, _color(a), 7, 3.0)
		_pegar(e, a, mult, cobrado, func(p: Vector3) -> bool:
			var d := p - at
			var lejos := V._flat(d).length()
			return lejos >= r0 and lejos <= r1 and absf(d.y) < 2.4)
	if espera <= 0.0:
		cae.call()
		return
	Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, r1, 0.0, _color(a), espera, true)
	if r0 > 0.0:
		Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, r0, 0.0, HILO, espera, true)
	V._later(e, espera, cae)

## Franja recta entre dos lugares.
static func _tira(e: Enemy, a: Dictionary, desde: Vector3, hasta: Vector3, ancho: float, espera: float, mult: float, cobrado: Dictionary) -> void:
	var largo := V._flat(hasta - desde).length()
	if largo < 0.05:
		return
	var dir := V._flat(hasta - desde) / largo
	var lado := C._lado(dir)
	var cae := func() -> void:
		for k in 3:
			EnemyFx.burst(e, desde.lerp(hasta, (k + 0.5) / 3.0) + Vector3.UP * 0.2, _color(a), 8, 2.8)
		_pegar(e, a, mult, cobrado, func(p: Vector3) -> bool:
			var d := p - desde
			var x := d.dot(dir)
			return x >= 0.0 and x <= largo and absf(d.dot(lado)) <= ancho * 0.5 and absf(d.y) < 2.4)
	if espera <= 0.0:
		cae.call()
		return
	Telegraph.spawn(e, &"line", desde, dir, largo, ancho, _color(a), espera, true)
	V._later(e, espera, cae)

## Porción de `grados`, del radio `r0` al `r1`.
static func _gajo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3, r0: float, r1: float, grados: float, espera: float, mult: float, cobrado: Dictionary) -> void:
	var cae := func() -> void:
		EnemyFx.burst(e, at + dir * (r0 + r1) * 0.5 + Vector3.UP * 0.2, _color(a), 16, 3.8)
		_pegar(e, a, mult, cobrado, func(p: Vector3) -> bool:
			var d := V._flat(p - at)
			return d.length() >= r0 and d.length() <= r1 and absf(p.y - at.y) < 2.4 and (d.length() < 0.4 or rad_to_deg(dir.angle_to(d)) <= grados * 0.5))
	if espera <= 0.0:
		cae.call()
		return
	Telegraph.spawn(e, &"cone", at, dir, r1, grados, _color(a), espera, true)
	V._later(e, espera, cae)

static func _vuelta(at: Vector3, ang: float, r: float) -> Vector3:
	return at + Vector3.FORWARD.rotated(Vector3.UP, ang) * r


# --- Los veinte que devuelven los pasos ---

## Alfiletero: en cada pisada queda un alfiler con punta para los dos lados, atravesado al camino. Se esquiva entre alfiler y alfiler.
static func _alfileres(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var rumbo := _rumbo(e, h)
	for i in h.size():
		var paso := V._flat(h[mini(i + 1, h.size() - 1)] - h[maxi(i - 1, 0)])
		# El que se quedó quieto recibe los cuatro en estrella.
		var lado := C._lado(paso.normalized()) if paso.length() > 0.6 else C._lado(rumbo).rotated(Vector3.UP, PI * 0.25 * i)
		_tira(e, a, h[i] - lado * 3.4, h[i] + lado * 3.4, 0.75, 0.8, 0.8, cobrado)

## Bobina: el hilo del recorrido corta por donde pasaste, y al tensarse corta otra vez derecho, de la primera pisada a la última.
static func _filo_tendido(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	for i in h.size() - 1:
		_tira(e, a, h[i], h[i + 1], 1.0, 0.65, 0.65, cobrado)
	var d := _rumbo(e, h)
	V._later(e, 0.65, func() -> void:
		_tira(e, a, h[0] - d * 2.6, h[h.size() - 1] + d * 2.6, 1.3, 0.7, 0.85, cobrado))

## Cordero: de cada lugar donde estuviste sale un corderito de vapor, y los tres corren a buscar calor al último.
static func _balido(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var fin: Vector3 = h.back()
	for i in 3:
		# Si no se movió, los corderos llegan igual, desde afuera.
		var desde := h[i] if h[i].distance_to(fin) > 1.6 else _vuelta(fin, TAU * i / 3.0, 4.2)
		EnemyAttacks.beam_visual(e, desde + Vector3.UP * 0.3, fin + Vector3.UP * 0.3, &"arcano", 0.02)
		for s in 3:
			_disco(e, a, desde.lerp(fin, s / 3.0), 0.95, 0.55 + 0.3 * s, 0.5, cobrado)
	_disco(e, a, fin, 2.1, 1.5, 0.9, cobrado)

## Costurero: el piso es una caja de nueve compartimentos. Se cierran primero los que pisaste y después todos los demás.
static func _compartimentos(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var dir := V._dir(e, h[0])
	var lado := C._lado(dir)
	var centro := _medio(h)
	for i in 9:
		var c := centro + lado * 2.5 * (i % 3 - 1) + dir * 2.5 * (floori(i / 3.0) - 1)
		var usado := false
		for p in h:
			var d := p - c
			usado = usado or (absf(d.dot(dir)) <= 1.25 and absf(d.dot(lado)) <= 1.25)
		_tira(e, a, c - dir * 1.2, c + dir * 1.2, 2.4, 0.85 if usado else 1.75, 0.8, cobrado)

## Devanadora: enrolla el camino. Un lazo del tamaño de lo que anduviste se cierra en tres vueltas sobre el medio.
static func _nudo(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var centro := _medio(h)
	var r := 2.8
	for p in h:
		r = maxf(r, minf(V._flat(p - centro).length() + 1.4, 5.2))
	for k in 3:
		_ronda(e, a, centro, r * (2 - k) / 3.0, r * (3 - k) / 3.0, 0.75 + 0.45 * k, 0.55 + 0.15 * k, cobrado)

## Esquila: las pisadas suenan al revés, de la última a la primera. Cada campanada golpea alrededor; justo en la huella no se oye.
static func _repique(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	for k in h.size():
		_ronda(e, a, h[h.size() - 1 - k], 1.15, 3.1, 0.75 + 0.55 * k, 0.6, cobrado)

## Estopa: aprendió tu manera de caminar y la firma de nuevo empezando donde estés parado. Hay que moverse distinto.
static func _firma(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var aca := _ahora(e, a, h[0])
	var d := _rumbo(e, h)
	var quieto := h[0].distance_to(h[h.size() - 1]) < 1.2
	var previo := aca
	for i in range(1, h.size()):
		var trazo := aca + h[i] - h[0]
		if quieto: # sin nombre que copiar, garabatea una zeta
			trazo = aca + d * 1.1 * i + C._lado(d) * (1.2 if i % 2 == 1 else -1.2)
		_tira(e, a, previo, trazo, 1.2, 0.5 + 0.2 * i, 0.6, cobrado)
		previo = trazo

## Golondrina: de cada pisada levanta vuelo una, hacia la pisada que sigue, y no para en ella.
static func _bandada(e: Enemy, a: Dictionary, h: Array[Vector3]) -> void:
	for i in h.size():
		var d := V._flat(h[(i + 1) % h.size()] - h[i])
		var dir := d.normalized() if d.length() > 0.6 else V._dir(e, h[0]).rotated(Vector3.UP, TAU * i / h.size())
		var nido := h[i] - dir * 1.5
		Telegraph.spawn(e, &"line", nido, dir, 7.0, 0.5, HILO, 0.6 + 0.12 * i, true)
		V._later(e, 0.6 + 0.12 * i, func() -> void:
			EnemyProjectile.fire(e, e.combatant, nido + Vector3.UP * 0.95, dir, 10.5, e.attack_damage(a) * 0.75, StringName(a.element),
				{"statuses": e.attack_statuses(a), "radius": 0.3, "life": 0.8}))

## Huso: hila tu sombra. Va pisando donde pisaste, casi un segundo atrás; no anota nada: cada pisada vuelve sola.
static func _sombra(e: Enemy, a: Dictionary, locked: Vector3, cobrado: Dictionary) -> void:
	for i in 8:
		var pisar := func() -> void:
			_disco(e, a, _ahora(e, a, locked), 1.15, 0.9, 0.6, cobrado)
		if i == 0:
			pisar.call()
		else:
			V._later(e, 0.3 * i, pisar)

## Lanzadera: por cada pisada cruza una pasada de trama, y cada pasada corre para el lado contrario que la anterior.
static func _trama(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var dir := V._dir(e, h[0])
	var lado := C._lado(dir)
	for i in h.size():
		var mano := 1.0 if i % 2 == 0 else -1.0
		var c := h[i] + dir * (i - 1.5) * 1.2
		for j in 3:
			var x := (j - 1.5) * 2.6 * mano
			_tira(e, a, c + lado * x, c + lado * (x + 2.6 * mano), 1.1, 0.6 + 0.4 * i + 0.14 * j, 0.6, cobrado)

## Lavandera: agarra tu camino de las dos puntas y lo retuerce: dos abanicos enfrentados que giran de a sesenta grados.
static func _retorcida(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var centro := h[0].lerp(h[h.size() - 1], 0.5)
	var eje := _rumbo(e, h)
	for k in 3:
		var d := eje.rotated(Vector3.UP, deg_to_rad(60.0 * k))
		for punta: float in [-1.0, 1.0]:
			_gajo(e, a, centro, d * punta, 0.0, 4.4, 58.0, 0.7 + 0.5 * k, 0.65, cobrado)

## Leva: una excéntrica no pega parejo. Medio círculo para donde ibas, silencio, el otro medio y un rebote corto enseguida.
static func _excentrica(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var d := _rumbo(e, h)
	_gajo(e, a, h[0], d, 0.0, 4.6, 180.0, 0.7, 0.75, cobrado)
	_gajo(e, a, h[0], -d, 0.0, 3.8, 180.0, 1.6, 0.75, cobrado)
	_gajo(e, a, h[0], d, 0.0, 2.4, 180.0, 1.85, 0.6, cobrado)

## Mantón: tres pisadas son las tres puntas de un paño. Primero se prenden las puntas y después cae el paño entero.
static func _luto(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var centro := _medio(h)
	var puntas: Array[Vector3] = []
	for i in 3:
		var d := V._flat(h[i] - centro)
		puntas.append(centro + d.normalized() * maxf(d.length() + 1.6, 2.8))
	# Si caminó derecho o no caminó, el paño saldría hecho un hilo: se corta uno de molde.
	var area := absf((puntas[1] - puntas[0]).cross(puntas[2] - puntas[0]).y) * 0.5
	if area < 5.0 or V._flat(h[0] - centro).length() < 0.3:
		var ang := V._dir(e, h[0]).signed_angle_to(Vector3.FORWARD, Vector3.UP)
		for i in 3:
			puntas[i] = _vuelta(centro, TAU * i / 3.0 - ang, 3.2)
	for i in 3:
		_disco(e, a, puntas[i], 0.9, 0.6, 0.4, cobrado)
		Telegraph.spawn(e, &"line", puntas[i], puntas[(i + 1) % 3] - puntas[i], puntas[i].distance_to(puntas[(i + 1) % 3]), 0.35, _color(a), 1.4, true)
	V._later(e, 1.4, func() -> void:
		for p in puntas:
			EnemyFx.burst(e, p.lerp(centro, 0.5) + Vector3.UP * 0.3, _color(a), 18, 3.2)
		var q := [Vector2(puntas[0].x, puntas[0].z), Vector2(puntas[1].x, puntas[1].z), Vector2(puntas[2].x, puntas[2].z)]
		_pegar(e, a, 1.0, cobrado, func(p: Vector3) -> bool:
			return absf(p.y - centro.y) < 2.4 and Geometry2D.point_is_inside_triangle(Vector2(p.x, p.z), q[0], q[1], q[2])))

## Mazo: cuatro mazazos parejos en tus cuatro pisadas. Y cuando parece que terminó, los dos golpes de más, donde estés.
static func _batan(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	for i in h.size():
		_disco(e, a, h[i], 1.5, 0.6 + 0.4 * i, 0.55, cobrado)
	V._later(e, 2.3, func() -> void:
		var aca := _ahora(e, a, h[0])
		_disco(e, a, aca, 1.5, 0.6, 0.6, cobrado)
		_disco(e, a, aca, 2.5, 0.95, 0.6, cobrado))

## Ovillo: prende el cabo en la primera pisada y la chispa corre por todo el recorrido hasta la carga del final.
static func _mecha(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var t := 0.4
	var chispas := 0
	for i in h.size() - 1:
		var n := clampi(ceili(h[i].distance_to(h[i + 1]) / 1.3), 1, 3)
		for k in n:
			if chispas == 0 or h[i].distance_to(h[i + 1]) > 0.4:
				_disco(e, a, h[i].lerp(h[i + 1], float(k) / n), 0.75, t, 0.4, cobrado)
				chispas += 1
				t += 0.11
	_disco(e, a, h[h.size() - 1], 2.7, t + 0.4, 1.0, cobrado)

## Rata: en cada pisada infla una pompa. Donde te quedaste, en vez de salir otra, la que había crece; las gordas tardan más.
static func _pompas(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var lugares: Array[Vector3] = [h[0]]
	var radios: Array[float] = [1.0]
	for i in range(1, h.size()):
		var ultimo: Vector3 = lugares.back()
		if h[i].distance_to(ultimo) < 0.9:
			radios[radios.size() - 1] += 0.55
		else:
			lugares.append(h[i])
			radios.append(1.0)
	for i in lugares.size():
		_disco(e, a, lugares[i], radios[i], 0.35 + 0.45 * radios[i] + 0.12 * i, 0.45 + 0.15 * radios[i], cobrado)

## Sabañón: planta un pie gigante sobre el camino. Talón, planta y los cinco dedos en abanico, del gordo al chiquito.
static func _dedos(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var d := _rumbo(e, h)
	var planta := h[0].lerp(h[h.size() - 1], 0.5) + d * 0.6
	_disco(e, a, planta - d * 1.9, 1.4, 0.6, 0.6, cobrado)
	_disco(e, a, planta, 1.7, 0.85, 0.6, cobrado)
	for i in 5:
		var dedo := planta + d.rotated(Vector3.UP, deg_to_rad(46.0 - 23.0 * i)) * 2.7
		_disco(e, a, dedo, 1.0 - 0.1 * i, 1.2 + 0.13 * i, 0.55, cobrado)

## Sapo: tiñe por donde pasaste y la tintura no se va: hay que buscarse otro camino para volver.
static func _tintura(e: Enemy, a: Dictionary, h: Array[Vector3]) -> void:
	var charcos: Array[Vector3] = []
	for i in h.size():
		var pisado := false
		for c in charcos:
			pisado = pisado or c.distance_to(h[i]) < 1.1
		if pisado:
			continue
		charcos.append(h[i])
		EnemyAttacks.beam_visual(e, e.cast_point(), h[i] + Vector3.UP * 0.2, StringName(a.element), 0.05)
		C._area(e, a, h[i], 0.7 + 0.14 * i, 0.6, {"radius": 1.35, "linger": 3.4, "tick": 0.85, "knockback": 0.0})

## Sombrero: tres copas boca abajo se cambian de lugar. Abajo de dos no hay nada, y ahí se está a salvo; la tercera es todo el resto.
static func _copa(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var centro := _medio(h)
	var ang := V._dir(e, h[0]).signed_angle_to(Vector3.FORWARD, Vector3.UP)
	var copas: Array[Vector3] = []
	for i in 3: # si quedaron encimadas, las separa
		var d := V._flat(h[i] - centro)
		copas.append(h[i] if d.length() > 1.7 else _vuelta(centro, TAU * i / 3.0 - ang, 2.4))
	for k in 2:
		V._later(e, 0.25 + 0.35 * k, func() -> void:
			for i in 3:
				EnemyAttacks.beam_visual(e, copas[i] + Vector3.UP * 0.6, copas[(i + 1 + k) % 3] + Vector3.UP * 0.6, &"arcano", 0.035))
	var reparos: Array[Vector3] = [copas[0], copas[1]]
	Telegraph.spawn(e, &"circle", centro, Vector3.FORWARD, 5.4, 0.0, _color(a), 1.6, true)
	for r in reparos:
		Telegraph.spawn(e, &"circle", r, Vector3.FORWARD, 1.35, 0.0, HILO, 1.6, true)
	V._later(e, 1.6, func() -> void:
		for k in 8:
			EnemyFx.burst(e, _vuelta(centro, TAU * k / 8.0, 3.6) + Vector3.UP * 0.3, _color(a), 10, 3.6)
		_pegar(e, a, 1.1, cobrado, func(p: Vector3) -> bool:
			for r in reparos:
				if V._flat(p - r).length() <= 1.45:
					return false
			return V._flat(p - centro).length() <= 5.4 and absf(p.y - centro.y) < 2.4))

## Tijereta: abre la tijera sobre tu camino, con el eje en la primera pisada, y la cierra en tres chasquidos.
static func _tijera(e: Enemy, a: Dictionary, h: Array[Vector3], cobrado: Dictionary) -> void:
	var d := _rumbo(e, h)
	var eje := h[0] - d * 2.2
	for k in 3:
		var grados: float = [42.0, 20.0, 0.0][k]
		var hojas: Array[float] = [-1.0, 1.0]
		if k == 2:
			hojas = [0.0]
		for lado in hojas:
			_tira(e, a, eje, eje + d.rotated(Vector3.UP, deg_to_rad(grados * lado)) * 7.5, 1.0 if k < 2 else 1.7, 0.6 + 0.42 * k, 0.6 if k < 2 else 0.9, cobrado)


# --- Los veinte de cerca ---

static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3, cobrado: Dictionary) -> void:
	var base := e.global_position
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var reach := float(a.get("range", 3.2))
	var at := _alcance(e, a, locked)
	match StringName(a.fx):
		&"acerico": # ocho alfileres para afuera, y otros ocho en los huecos
			for k in 16:
				var rayo := dir.rotated(Vector3.UP, TAU * (k % 8) / 8.0 + (PI / 8.0 if k >= 8 else 0.0))
				_tira(e, a, base, base + rayo * reach, 0.55, 0.0 if k < 8 else 0.5, 0.8, cobrado)
		&"muesca": # la vuelta entera menos el bocado que le falta: el reparo está a su espalda
			_gajo(e, a, base, dir, 0.0, reach, 290.0, 0.0, 1.0, cobrado)
		&"topeton": # empuja derecho y deja el calor donde topó
			_tira(e, a, base, base + dir * reach, 1.3, 0.0, 1.0, cobrado)
			C._area(e, a, base + dir * reach, 0.35, 0.35, {"radius": 1.1, "linger": 1.6, "tick": 0.7, "knockback": 0.0})
		&"tapa": # la tapa adelante, y enseguida los cajones a los costados
			_tira(e, a, base, base + dir * 2.8, 2.2, 0.0, 1.0, cobrado)
			for s: float in [-1.0, 1.0]:
				_tira(e, a, base + dir * 0.6 + lado * s * 1.1, base + dir * 0.6 + lado * s * 3.6, 1.2, 0.45, 0.7, cobrado)
		&"mecedora": # adentro, afuera, adentro: el ritmo de hamacar
			_disco(e, a, base, 1.8, 0.0, 0.8, cobrado)
			_ronda(e, a, base, 1.8, reach, 0.55, 0.8, cobrado)
			_disco(e, a, base, 1.8, 1.1, 0.8, cobrado)
		&"labio": # cae el borde de la campana, y al que quedó adentro lo encuentra el badajo
			_ronda(e, a, at, 1.2, 2.3, 0.25, 0.9, cobrado)
			_disco(e, a, at, 1.2, 0.75, 0.9, cobrado)
		&"flecos": # cinco hilachas desparejas, cada una con su largo y su demora
			for f: Array in [[-50.0, 2.6, 0.0], [4.0, reach, 0.0], [-22.0, reach, 0.16], [34.0, 3.4, 0.3], [56.0, 2.4, 0.44]]:
				_tira(e, a, base, base + dir.rotated(Vector3.UP, deg_to_rad(float(f[0]))) * float(f[1]), 0.8, float(f[2]), 0.7, cobrado)
		&"lazada": # una oreja del moño, la otra, y el nudo
			_disco(e, a, at + lado * 1.35, 1.0, 0.2, 0.7, cobrado)
			_disco(e, a, at - lado * 1.35, 1.0, 0.42, 0.7, cobrado)
			_disco(e, a, at, 0.85, 0.78, 1.0, cobrado)
		&"espiral": # la punta marca una espiral que se abre
			for k in 8:
				_disco(e, a, base + dir.rotated(Vector3.UP, TAU * k / 7.0) * (0.9 + 0.32 * k), 1.0 + 0.04 * k, 0.12 * k, 0.65, cobrado)
		&"ida_vuelta": # pasa por un carril y vuelve por el otro
			_tira(e, a, base + lado * 0.75, base + lado * 0.75 + dir * reach, 1.5, 0.0, 0.85, cobrado)
			_tira(e, a, base - lado * 0.75 + dir * reach, base - lado * 0.75, 1.5, 0.45, 0.85, cobrado)
		&"paletazo": # el golpe de la pala y las tres salpicaduras
			_tira(e, a, base, base + dir * 3.0, 1.7, 0.0, 1.0, cobrado)
			for k in 3:
				_disco(e, a, base + dir.rotated(Vector3.UP, deg_to_rad(48.0 * (k - 1))) * reach, 0.85, 0.4, 0.55, cobrado)
		&"salto_eje": # la leva empuja tres veces, cada una más lejos y más finita, y nunca al mismo tiempo
			_gajo(e, a, base, dir, 0.0, 2.6, 104.0, 0.0, 0.8, cobrado)
			_gajo(e, a, base, dir, 0.0, 3.4, 60.0, 0.24, 0.7, cobrado)
			_gajo(e, a, base, dir, 0.0, reach, 30.0, 0.85, 1.0, cobrado)
		&"abrazo": # se cierra desde los costados: por adelante se escapa primero y al final no
			for k in 3:
				for s: float in ([-1.0, 1.0] if k < 2 else [0.0]):
					_gajo(e, a, base, dir.rotated(Vector3.UP, deg_to_rad((92.0 - 46.0 * k) * s)), 0.0, reach, 48.0, 0.28 * k, 0.85, cobrado)
		&"compresion": # el mazazo, y cuatro grietas en cruz desde donde cayó
			_disco(e, a, at, 1.7, 0.2, 1.1, cobrado)
			for k in 4:
				var grieta := dir.rotated(Vector3.UP, PI * 0.25 + PI * 0.5 * k)
				_tira(e, a, at + grieta * 1.5, at + grieta * 4.0, 0.7, 0.65, 0.5, cobrado)
		&"vuelta_ascua": # da una vuelta alrededor del blanco y se deja caer en el medio
			for k in 7:
				_disco(e, a, _vuelta(at, TAU * k / 7.0, 2.0), 0.85, 0.25 + 0.13 * k, 0.7, cobrado)
			_disco(e, a, at, 0.9, 1.35, 0.7, cobrado)
		&"patinada": # se va de costado en cada baldosa: zigzag
			var previo := base
			for k in 3:
				var sigue := base + dir * reach * (k + 1) / 3.0 + lado * (1.1 if k % 2 == 0 else -1.1)
				_tira(e, a, previo, sigue, 1.1, 0.17 * k, 0.75, cobrado)
				previo = sigue
		&"talon": # pisa adelante para que lo rodees, y el talonazo sale para atrás
			_tira(e, a, base, base + dir * reach, 1.8, 0.0, 0.8, cobrado)
			_gajo(e, a, base, -dir, 0.0, reach, 170.0, 0.45, 1.0, cobrado)
		&"lengua": # la lengua trae, la boca espera
			var tiron: Dictionary = a.duplicate()
			tiron["knockback"] = -6.0
			_tira(e, tiron, base, base + dir * reach, 0.7, 0.0, 0.6, cobrado)
			_disco(e, a, base + dir * 1.2, 1.2, 0.6, 0.9, cobrado)
		&"visera": # baja el ala: pega el borde, y pegado a la copa hay sombra
			_gajo(e, a, base, dir, 1.35, reach, 160.0, 0.0, 1.0, cobrado)
		&"pellizco": # las dos hojas se cruzan en el blanco; en el cruce muerden las dos
			for s: float in [-1.0, 1.0]:
				var hoja := dir.rotated(Vector3.UP, deg_to_rad(38.0 * s))
				_tira(e, a, at - hoja * 2.2, at + hoja * 2.2, 0.7, 0.25, 0.75, cobrado)

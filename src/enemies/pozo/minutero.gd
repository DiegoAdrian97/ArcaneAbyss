extends RefCounted
## Los cuarenta golpes del Pozo de los Minutos (Desierto de Cristal): dos por especie, uno de cerca que sale del cuerpo y uno
## grande que es una manera distinta de mover las agujas. En data: "shape": &"minutero", "fx": cuál.
## Las reglas del reloj valen para todos: la aguja avisa antes de pasar, lo dorado no cobra (es el eje, o la sombra)
## y nadie paga más de dos campanadas por golpe.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco
const ORO := Color("ffe390")

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"varillas": _varillas(e, a, locked)
		&"compas": _compas(e, a, locked)
		&"chorro": _chorro(e, a, locked)
		&"leguas": _leguas(e, a, locked)
		&"enjambre": _enjambre(e, a, locked)
		&"noria": _noria(e, a, locked)
		&"culebra": _culebra(e, a, locked)
		&"sopor": _sopor(e, a, locked)
		&"firma": _firma(e, a, locked)
		&"restituida": _restituida(e, a, locked)
		&"poroso": _poroso(e, a, locked)
		&"vuelco": _vuelco(e, a, locked)
		&"albada": _albada(e, a, locked)
		&"ceca": _ceca(e, a, locked)
		&"romana": _romana(e, a, locked)
		&"pendulo": _pendulo(e, a, locked)
		&"reinado": _reinado(e, a, locked)
		&"calle": _calle(e, a, locked)
		&"mediodia": _mediodia(e, a, locked)
		&"molino": _molino(e, a, locked)
		_: _de_cerca(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var dir := V._flat(to)
	var frente := dir.normalized()
	var lado := C._lado(frente)
	var base := e.global_position
	var at := V._clamped(e, a, base + dir)
	match StringName(a.fx):
		# Los grandes: la parte de la esfera que van a recorrer las agujas.
		&"varillas": return Telegraph.spawn(e, &"cone", base, dir, 8.0, 126.0, col, w)
		&"compas": return Telegraph.spawn(e, &"circle", base, dir, 3.4, 0.0, col, w)
		&"chorro": return Telegraph.spawn(e, &"line", base, dir, 8.0, 1.0, col, w)
		&"leguas": return Telegraph.spawn(e, &"line", base, dir, 3.0, 1.7, col, w)
		&"enjambre": return Telegraph.spawn(e, &"circle", at, dir, 4.5, 0.0, col, w)
		&"noria": return Telegraph.spawn(e, &"circle", at, dir, 4.1, 0.0, col, w)
		&"culebra": return Telegraph.spawn(e, &"line", base, dir, reach, 4.4, col, w)
		&"sopor": return Telegraph.spawn(e, &"circle", base, dir, 9.0, 0.0, ORO, w)
		&"firma": return Telegraph.spawn(e, &"circle", at, dir, 1.0, 0.0, col, w)
		&"restituida": return Telegraph.spawn(e, &"circle", at, dir, 5.4, 0.0, col, w)
		&"poroso": return Telegraph.spawn(e, &"cone", base, -dir, 5.0, 60.0, col, w)
		&"vuelco": return Telegraph.spawn(e, &"line", at - frente * 5.5, dir, 11.0, 1.2, col, w)
		&"albada": return Telegraph.spawn(e, &"line", at - lado * 7.8, lado, 15.6, 0.5, ORO, w)
		&"ceca": return Telegraph.spawn(e, &"circle", at, dir, 5.2, 0.0, col, w)
		&"romana": return Telegraph.spawn(e, &"line", at - lado * 5.4, lado, 10.8, 1.0, col, w)
		&"pendulo": return Telegraph.spawn(e, &"cone", base, dir, 8.4, 110.0, col, w)
		&"reinado": return Telegraph.spawn(e, &"circle", base, dir, 4.0, 0.0, col, w)
		&"calle": return Telegraph.spawn(e, &"line", base, dir, 9.0, 3.0, ORO, w)
		&"mediodia": return Telegraph.spawn(e, &"cone", base, dir, 8.5, 86.0, col, w)
		&"molino": return Telegraph.spawn(e, &"circle", at, dir, 4.8, 0.0, col, w)
		# Los de cerca: la forma del miembro que pega.
		&"varillazo": return Telegraph.spawn(e, &"cone", base, dir, reach, 92.0, col, w)
		&"teclas": return Telegraph.spawn(e, &"line", base + frente * 0.5, dir, reach, 3.6, col, w)
		&"gotero": return Telegraph.spawn(e, &"circle", at, dir, 0.8, 0.0, col, w)
		&"tiron": return Telegraph.spawn(e, &"line", base, dir, reach, 1.7, col, w)
		&"punzada": return Telegraph.spawn(e, &"line", base, dir, reach, 0.9, col, w)
		&"asa": return Telegraph.spawn(e, &"cone", base, dir, 3.1, 180.0, col, w)
		&"nudo": return Telegraph.spawn(e, &"circle", at, dir, 2.3, 0.0, col, w)
		&"parpados": return Telegraph.spawn(e, &"line", base, dir, 3.8, 3.2, col, w)
		&"pisada": return Telegraph.spawn(e, &"line", base, dir, 4.2, 2.2, col, w)
		&"ras": return Telegraph.spawn(e, &"circle", base, dir, 1.7, 0.0, col, w)
		&"alcuza": return Telegraph.spawn(e, &"cone", base, dir, 4.0, 46.0, col, w)
		&"arena": return Telegraph.spawn(e, &"cone", base, dir, 2.4, 70.0, col, w)
		&"silbo": return Telegraph.spawn(e, &"cone", base, dir, 1.2, 60.0, col, w)
		&"canto": return Telegraph.spawn(e, &"line", base, dir, 3.6, 0.6, col, w)
		&"platillos": return Telegraph.spawn(e, &"line", base + frente * 1.5 - lado * 2.6, lado, 5.2, 1.0, col, w)
		&"motas": return Telegraph.spawn(e, &"circle", base, dir, 2.7, 0.0, col, w)
		&"eco": return Telegraph.spawn(e, &"line", base, dir, reach, 0.5, col, w)
		&"pliegue": return Telegraph.spawn(e, &"line", base + frente * 2.3, dir, 1.2, 3.4, col, w)
		&"manivela": return Telegraph.spawn(e, &"cone", base, dir, 2.9, 220.0, col, w)
		&"pisoton": return Telegraph.spawn(e, &"circle", base, dir, 2.1, 0.0, col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.5, 0.0, col, w)


# --- Con qué se cobra ---

## Avisa una figura y a los `espera` segundos le cobra al que esté adentro. Las figuras son las de Telegraph: círculo
## (`largo` es el radio), porción (`extra` en grados) y franja (`extra` es el ancho). Lo que cae a menos de `libre` del origen no paga.
## `golpes` lleva la cuenta de campanadas por blanco y se comparte entre todas las figuras de un mismo golpe.
static func _marca(e: Enemy, a: Dictionary, golpes: Dictionary, forma: StringName, origen: Vector3, dir: Vector3, largo: float, extra: float,
		espera: float, mult: float, libre := 0.0) -> void:
	var color := EnemyFx.color(StringName(a.element))
	Telegraph.spawn(e, forma, origen, dir, largo, extra, color, espera, true)
	if libre > 0.0:
		Telegraph.spawn(e, forma, origen, dir, libre, extra, ORO, espera, true)
	V._later(e, espera, func() -> void:
		var medio := origen if forma == &"circle" else origen + dir * (largo + libre) * 0.5
		EnemyFx.burst(e, medio + Vector3.UP * 0.25, color, 12, 3.0)
		_cobrar(e, a, golpes, mult, func(p: Vector3) -> bool: return _adentro(forma, origen, dir, largo, extra, libre, p)))

static func _adentro(forma: StringName, origen: Vector3, dir: Vector3, largo: float, extra: float, libre: float, p: Vector3) -> bool:
	var d := V._flat(p - origen)
	if forma == &"line":
		var x := d.dot(dir)
		return x >= libre and x <= largo and absf(d.dot(C._lado(dir))) <= extra * 0.5
	if d.length() < libre or d.length() > largo:
		return false
	return forma == &"circle" or d.length() < 0.4 or rad_to_deg(dir.angle_to(d)) <= extra * 0.5

## Le cobra a cada blanco para el que `adentro` dé que sí, hasta dos campanadas por golpe.
static func _cobrar(e: Enemy, a: Dictionary, golpes: Dictionary, mult: float, adentro: Callable) -> void:
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var p := c.world_position()
		if int(golpes.get(c.uid, 0)) < 2 and absf(p.y - e.global_position.y) < 3.0 and adentro.call(p):
			golpes[c.uid] = int(golpes.get(c.uid, 0)) + 1
			EnemyAttacks.strike(e, a, c, mult)

## La aguja de siempre: una franja que sale del eje, entre los radios `r0` y `r1`, con el destello dorado en el medio.
static func _aguja(e: Enemy, a: Dictionary, golpes: Dictionary, eje: Vector3, ang: float, r0: float, r1: float, ancho: float, espera: float, mult: float) -> void:
	var dir := _hora(ang)
	EnemyFx.burst(e, eje + Vector3.UP * 0.18, ORO, 5, 1.2)
	_marca(e, a, golpes, &"line", eje + dir * r0, dir, r1 - r0, ancho, espera, mult)
	V._later(e, espera, func() -> void: _rayo(e, a, eje + dir * r0, eje + dir * r1, 0.06))

static func _rayo(e: Enemy, a: Dictionary, desde: Vector3, hasta: Vector3, grueso: float, alto := 0.5) -> void:
	EnemyAttacks.beam_visual(e, desde + Vector3.UP * alto, hasta + Vector3.UP * alto, StringName(a.element), grueso)

## Hacia dónde apunta la aguja en el ángulo `ang`. Restar ángulo es avanzar como el reloj.
static func _hora(ang: float) -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, ang)

## El ángulo de la dirección `v`: lo contrario de _hora.
static func _rumbo(v: Vector3) -> float:
	return atan2(-v.x, -v.z)


# --- Las agujas ---

## Abanico: siete varillas se abren de un lado al otro y vuelven salteadas. Conviene pasar por atrás de la que recién bajó.
static func _varillas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var mano := 1.0 if randf() < 0.5 else -1.0
	var frente := _rumbo(V._dir(e, locked))
	for k in 7:
		_marca(e, a, golpes, &"cone", e.global_position, _hora(frente + mano * deg_to_rad(18.0 * (k - 3))), 8.0, 18.0, 0.35 + 0.16 * k, 0.7)
	for k in 3:
		_marca(e, a, golpes, &"cone", e.global_position, _hora(frente + mano * deg_to_rad(18.0 * (2 - 2 * k))), 8.0, 18.0, 1.85 + 0.3 * k, 0.7)

## Acordeón: la esfera respira. Donde la hora sopla cerca, la de al lado sopla lejos, y en cada compás se cambian.
static func _compas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	var frente := _rumbo(V._dir(e, locked))
	for vez in 3:
		V._later(e, 0.05 + 0.85 * vez, func() -> void:
			for k in 6:
				var dir := _hora(frente + TAU * k / 6.0)
				if (k + vez) % 2 == 0:
					_marca(e, a, golpes, &"cone", base, dir, 3.4, 60.0, 0.8, 0.7)
				else:
					_marca(e, a, golpes, &"cone", base, dir, 7.5, 60.0, 0.8, 0.7, 3.4))

## Alacrán: un chorro largo que late como escape de reloj viejo. Dos horas para adelante, media para atrás.
static func _chorro(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var ang := _rumbo(V._dir(e, locked)) + deg_to_rad(70.0)
	for k in 10:
		var hacia := ang
		V._later(e, 0.05 + 0.24 * k, func() -> void: _aguja(e, a, golpes, e.global_position, hacia, 1.1, 8.0, 1.0, 0.36, 0.75))
		ang += deg_to_rad(18.0 if k % 3 == 2 else -34.0)

## Alfombra: la aguja se desenrolla, clava la punta y el eje se muda ahí. Cada legua dobla en la hora entera más cercana a su presa.
static func _leguas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var punta := [e.global_position] # el eje viaja con la alfombra
	for k in 5:
		V._later(e, 0.05 + 0.46 * k, func() -> void:
			var eje: Vector3 = punta[0]
			var ang := snappedf(_rumbo(V._flat(C._ahora(e, a, locked) - eje)), TAU / 12.0)
			_aguja(e, a, golpes, eje, ang, 0.0, 3.0, 1.7, 0.55, 0.8)
			punta[0] = eje + _hora(ang) * 3.0)

## Avispa: doce gotas en las doce horas, y cada una cruza la esfera hasta cinco horas más allá. Entre cuerda y cuerda queda lugar.
static func _enjambre(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked))
	for k in 12:
		EnemyFx.burst(e, at + _hora(desde + TAU * k / 12.0) * 4.5 + Vector3.UP * 0.5, ORO, 3, 0.8)
	for k in 8:
		var sale := at + _hora(desde - TAU * (k * 5) / 12.0) * 4.5
		var llega := at + _hora(desde - TAU * (k * 5 + 5) / 12.0) * 4.5
		_marca(e, a, golpes, &"line", sale, sale.direction_to(llega), sale.distance_to(llega), 0.75, 0.45 + 0.19 * k, 0.6)
		V._later(e, 0.45 + 0.19 * k, func() -> void: _rayo(e, a, sale, llega, 0.05, 0.9))

## Baldista: la noria vuelca un balde por cuarto de hora y el charco queda. Se le corre a contramano, y al final el agua busca el medio.
static func _noria(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(-V._dir(e, locked))
	for k in 4:
		var balde := at + _hora(desde - TAU * k / 4.0) * 2.5
		C._area(e, a, balde, 0.45 + 0.4 * k, 0.65, {"radius": 1.6, "linger": 1.3, "tick": 0.65, "knockback": 0.0})
		V._later(e, 0.1 + 0.4 * k, func() -> void: _rayo(e, a, at + Vector3.UP * 2.6, balde + Vector3.UP * 1.4, 0.07))
	C._area(e, a, at, 2.35, 0.9, {"radius": 1.5})

## Cuerda: la aguja perdió la rectitud. Tres eses que se contradicen; el valle de una es la cresta de la siguiente.
static func _culebra(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	var dir := V._dir(e, locked)
	for vez in 3:
		var fase: float = [0.0, PI, PI * 0.5][vez]
		V._later(e, 0.05 + 0.7 * vez, func() -> void:
			for k in 8:
				var p := base + dir * (1.4 + 1.1 * k) + C._lado(dir) * sin(k * 0.95 + fase) * 1.7
				_marca(e, a, golpes, &"circle", p, dir, 0.8, 0.0, 0.5 + 0.05 * k, 0.75))

## Custodia: la ronda. Mientras la aguja camina, se camina; cuando abre los párpados paga el que se siga moviendo.
static func _sopor(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	for vez in 3:
		var antes := {}
		V._later(e, 0.05 + 1.25 * vez, func() -> void:
			Telegraph.spawn(e, &"circle", base, Vector3.FORWARD, 9.0, 0.0, ORO, 0.75, true)
			var fin := _rumbo(V._flat(C._ahora(e, a, locked) - base))
			for k in 6:
				V._later(e, 0.13 * k, func() -> void: _rayo(e, a, base, base + _hora(fin + TAU * (5 - k) / 12.0) * 8.6, 0.04, 1.2)))
		V._later(e, 0.8 + 1.25 * vez, func() -> void:
			Telegraph.spawn(e, &"circle", base, Vector3.FORWARD, 9.0, 0.0, Color("ff5a34"), 0.42, true))
		# Los primeros dos décimos son de gracia: nadie frena en seco.
		V._later(e, 1.0 + 1.25 * vez, func() -> void:
			for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
				antes[c.uid] = c.world_position())
		V._later(e, 1.22 + 1.25 * vez, func() -> void:
			_cobrar(e, a, golpes, 0.85, func(p: Vector3) -> bool:
				return V._flat(p - base).length() <= 9.0 and not antes.values().any(func(q: Vector3) -> bool: return V._flat(p - q).length() < 0.5)))

## Escriba: firma donde vas a estar. Mide el paso un instante y pone las huellas por delante; después tacha el renglón entero.
static func _firma(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var antes := C._ahora(e, a, locked)
	V._later(e, 0.22, func() -> void:
		var ahora := C._ahora(e, a, locked)
		var paso := V._flat(ahora - antes) / 0.22
		if paso.length() < 1.0: # al que espera quieto le firma el camino hasta los pies
			paso = V._dir(e, ahora) * 2.6
			ahora -= paso * 1.3
		paso = paso.limit_length(5.5)
		var dir := paso.normalized()
		for k in 5:
			var huella := ahora + paso * (0.35 + 0.35 * k) + C._lado(dir) * (0.35 if k % 2 == 0 else -0.35)
			_marca(e, a, golpes, &"circle", huella, dir, 0.9, 0.0, 0.5 + 0.2 * k, 0.65)
		V._later(e, 1.35, func() -> void: _marca(e, a, golpes, &"line", ahora, dir, paso.length() * 1.75 + 0.9, 1.3, 0.6, 0.85)))

## Escudilla: la rotura al revés. Seis agujas que se recogen de afuera hacia el eje, y ahí la taza vuelve a estar entera.
static func _restituida(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked)) + TAU / 12.0
	for k in 6:
		var dir := _hora(desde + TAU * k / 6.0)
		_rayo(e, a, at, at + dir * 5.4, 0.04)
		for j in 3:
			_marca(e, a, golpes, &"line", at + dir * (3.9 - 1.2 * j), dir, 1.5, 0.9, 0.6 + 0.3 * j, 0.6)
	V._later(e, 1.0, func() -> void: _marca(e, a, golpes, &"circle", at, Vector3.FORWARD, 1.9, 0.0, 0.75, 1.0))

## Iguana: la cola da la vuelta entera y gotea aceite en las horas pares. El hueco está pegado al cuerpo, o entre gota y gota.
static func _poroso(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	var desde := _rumbo(-V._dir(e, locked))
	Telegraph.spawn(e, &"circle", base, Vector3.FORWARD, 1.4, 0.0, ORO, 1.9, true)
	for k in 12:
		var ang := desde - TAU * k / 12.0
		V._later(e, 0.05 + 0.13 * k, func() -> void: _aguja(e, a, golpes, base, ang, 1.4, 5.0, 1.5, 0.32, 0.6))
		if k % 2 == 0:
			C._area(e, a, base + _hora(ang) * (2.4 if k % 4 == 0 else 4.2), 0.45 + 0.13 * k, 0.4, {"radius": 0.75, "linger": 1.6, "tick": 0.8, "knockback": 0.0})

## Lagarto: el reloj de arena se da vuelta cuatro veces, cada vez con menos arena. Los dos bulbos cobran y las cinturas salvan.
static func _vuelco(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked))
	var cae := 0.0
	for k in 4:
		var dura: float = [0.85, 0.72, 0.6, 0.48][k]
		var ang := desde + deg_to_rad([0.0, 90.0, 45.0, 135.0][k])
		V._later(e, 0.05 + cae, func() -> void:
			for s in 2:
				_marca(e, a, golpes, &"cone", at, _hora(ang + PI * s), 5.5, 74.0, dura, 0.75))
		cae += dura

## Mirlo: amanece de golpe. La aguja es una sombra: nace larguísima, al mediodía casi no está y vuelve a estirarse del otro lado.
static func _albada(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked)) + PI * 0.5
	Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, 0.4, 0.0, ORO, 2.6, true)
	for k in 9:
		var sol := PI * k / 8.0
		V._later(e, 0.05 + 0.22 * k, func() -> void:
			_rayo(e, a, at, at - _hora(desde - sol) * cos(sol) * 1.5, 0.05, 2.4)
			_aguja(e, a, golpes, at, desde - sol, 0.0, 1.8 + 6.0 * absf(cos(sol)), 1.5, 0.5, 0.75))

## Moneda: rueda de canto en espiral hacia el blanco y, cuando se queda sin fuerza, cae de cara. Se sale cruzando por donde ya pasó.
static func _ceca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(-V._dir(e, locked))
	for k in 13:
		var p := at + _hora(desde - 0.6 * k) * (5.2 - 0.34 * k)
		_marca(e, a, golpes, &"circle", p, Vector3.FORWARD, 0.95, 0.0, 0.35 + 0.11 * k, 0.6)
	V._later(e, 1.45, func() -> void: _marca(e, a, golpes, &"circle", at, Vector3.FORWARD, 2.6, 0.0, 0.8, 1.1))

## Pesador: la cruz sube y baja sobre el fiel, cada vez más corta. En el medio no pesa nada, hasta que se cae el fiel.
static func _romana(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var at := V._clamped(e, a, locked)
	var mano := 1.0 if randf() < 0.5 else -1.0
	var cae := 0.05
	for k in 5:
		var dura: float = [0.75, 0.65, 0.52, 0.42, 0.34][k]
		var s := mano if k % 2 == 0 else -mano
		V._later(e, cae, func() -> void:
			EnemyAttacks.beam_visual(e, at + lado * s * 3.2 + Vector3.UP * 0.5, at - lado * s * 3.2 + Vector3.UP * 2.2, StringName(a.element), 0.05)
			_marca(e, a, golpes, &"circle", at + lado * s * 3.1, dir, 2.5, 0.0, dura, 0.75))
		cae += dura
	V._later(e, cae, func() -> void: _marca(e, a, golpes, &"line", at - dir * 3.0, dir, 6.0, 1.5, 0.6, 1.0))

## Polvo: un péndulo que cuelga de la criatura. Tres oscilaciones, cada una más larga; se cruza cuando la lenteja está en la otra punta.
static func _pendulo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	var frente := _rumbo(V._dir(e, locked))
	for vez in 3:
		var va := 1.0 if vez % 2 == 0 else -1.0
		for k in 7:
			var p := base + _hora(frente + va * deg_to_rad(54.0 - 18.0 * k)) * (3.0 + 2.1 * vez)
			V._later(e, 0.05 + 0.8 * vez + 0.1 * k, func() -> void:
				_marca(e, a, golpes, &"circle", p, Vector3.FORWARD, 1.25, 0.0, 0.42, 0.75)
				V._later(e, 0.42, func() -> void: _rayo(e, a, base + Vector3.UP * 1.5, p, 0.03)))

## Rey: el reloj completo. La aguja corta apenas camina, la larga da vueltas, y cuando la alcanza dan las doce sobre tu cabeza.
static func _reinado(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	var doce := _rumbo(V._dir(e, locked))
	for k in 6:
		var falta := 6 - k
		V._later(e, 0.05 + 0.42 * k, func() -> void:
			_aguja(e, a, golpes, base, doce + deg_to_rad(15.0) * falta, 0.0, 4.0, 1.6, 0.42, 0.7)
			_aguja(e, a, golpes, base, doce + deg_to_rad(60.0) * falta, 0.0, 8.5, 0.9, 0.42, 0.7))
	V._later(e, 1.85, func() -> void: _marca(e, a, golpes, &"cone", base, _hora(doce), 8.5, 90.0, 1.0, 1.15))

## Toldo: cae el sol a plomo sobre toda la calle menos la franja de sombra, y la sombra se muda tres veces.
static func _calle(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	var frente := _rumbo(V._dir(e, locked))
	var mano := 1.0 if randf() < 0.5 else -1.0
	for k in 3:
		var dir := _hora(frente + mano * deg_to_rad([0.0, 34.0, -16.0][k]))
		V._later(e, 0.05 + 1.1 * k, func() -> void:
			Telegraph.spawn(e, &"circle", base, dir, 9.0, 0.0, EnemyFx.color(StringName(a.element)), 1.05, true)
			Telegraph.spawn(e, &"line", base, dir, 9.0, 3.0, ORO, 1.05, true)
			V._later(e, 1.05, func() -> void:
				for j in 8:
					EnemyFx.burst(e, base + _hora(TAU * j / 8.0) * 6.0 + Vector3.UP * 0.3, EnemyFx.color(StringName(a.element)), 8, 3.0)
				_cobrar(e, a, golpes, 0.85, func(p: Vector3) -> bool:
					return V._flat(p - base).length() <= 9.0 and not _adentro(&"line", base, dir, 9.0, 3.0, 0.0, p))))

## Torno: larga tres sogas de luz, los ganchos vuelven juntando lo que encuentran y al mediodía el tambor quema. Hay que irse a tiempo.
static func _mediodia(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var base := e.global_position
	var frente := _rumbo(V._dir(e, locked))
	for k in 3:
		var ang := frente + deg_to_rad(36.0 * (k - 1))
		_aguja(e, a, golpes, base, ang, 0.8, 8.5, 1.0, 0.45, 0.5)
		for j in 4:
			_marca(e, a, golpes, &"circle", base + _hora(ang) * (7.6 - 1.9 * j), Vector3.FORWARD, 1.0, 0.0, 0.85 + 0.2 * j, 0.5)
	C._area(e, a, base, 1.65, 0.08, {"radius": 7.5, "pull": 8.0, "knockback": 0.0})
	V._later(e, 1.65, func() -> void: _marca(e, a, golpes, &"circle", base, Vector3.FORWARD, 3.4, 0.0, 0.95, 1.15))

## Racimo: dos muelas giran por afuera con el reloj y una por adentro al revés. Donde se cruzan no queda uva sana.
static func _molino(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked))
	for k in 9:
		V._later(e, 0.05 + 0.24 * k, func() -> void:
			for s in 2:
				_marca(e, a, golpes, &"circle", at + _hora(desde + PI * s - 0.42 * k) * 3.5, Vector3.FORWARD, 1.25, 0.0, 0.5, 0.65)
			_marca(e, a, golpes, &"circle", at + _hora(desde + 0.7 * k) * 1.3, Vector3.FORWARD, 1.0, 0.0, 0.5, 0.65))


# --- De cerca ---

static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var golpes := {}
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var base := e.global_position
	var at := V._clamped(e, a, locked)
	var reach := float(a.get("range", 3.0))
	match StringName(a.fx):
		&"varillazo": # el abanico se cierra: de las puntas al medio, así que se sale para afuera
			for k in 3:
				for s: float in ([-1.0, 1.0] if k < 2 else [0.0]):
					_marca(e, a, golpes, &"line", base, dir.rotated(Vector3.UP, deg_to_rad(s * (38.0 - 19.0 * k))), reach, 0.8, 0.06 + 0.17 * k, 0.7)
		&"teclas": # primero las blancas y después las negras: hay que correrse una sola tecla
			for k in 5:
				_marca(e, a, golpes, &"line", base + dir * 0.5 + lado * 0.72 * (k - 2), dir, reach if k % 2 == 0 else reach * 0.75, 0.68, 0.06 if k % 2 == 0 else 0.5, 0.8)
		&"gotero": # tres gotas, cada una donde estés: la segunda se demora y la tercera se apura
			for k in 3:
				V._later(e, [0.02, 0.6, 0.85][k], func() -> void: _marca(e, a, golpes, &"circle", C._ahora(e, a, locked), dir, 0.85, 0.0, 0.32, 0.6))
		&"tiron": # tira de la alfombra que estás pisando y te espera con el rollo
			C._area(e, a, base + dir * 0.9, 0.08, 0.15, {"radius": reach, "pull": 6.0, "knockback": 0.0})
			_marca(e, a, golpes, &"line", base + dir * 1.1 - lado * 1.5, lado, 3.0, 1.7, 0.6, 1.0)
		&"punzada": # pica al pasar y vuelve a picar de espaldas, corrida un paso
			_marca(e, a, golpes, &"line", base, dir, reach + 1.2, 0.9, 0.05, 0.65)
			for s: float in [-1.0, 1.0]:
				_marca(e, a, golpes, &"line", base + dir * (reach + 1.2) + lado * s * 1.1, -dir, reach + 1.2, 0.7, 0.5, 0.65)
		&"asa": # el asa baja como un arco: pega en el borde y no toca al que se arrimó al balde
			_marca(e, a, golpes, &"cone", base, dir, 3.1, 180.0, 0.08, 1.0, 1.7)
		&"nudo": # el lazo cae por afuera y enseguida corre: adentro primero, afuera después
			_marca(e, a, golpes, &"circle", at, dir, 2.3, 0.0, 0.08, 0.65, 1.15)
			_marca(e, a, golpes, &"circle", at, dir, 1.15, 0.0, 0.52, 0.85)
		&"parpados": # párpado de abajo, párpado de arriba, y la pestaña donde se tocan
			_marca(e, a, golpes, &"line", base, dir, 1.2, 3.2, 0.06, 0.6)
			_marca(e, a, golpes, &"line", base + dir * 2.6, dir, 1.2, 3.2, 0.06, 0.6)
			_marca(e, a, golpes, &"line", base + dir * 1.2, dir, 1.4, 3.2, 0.6, 0.9)
		&"pisada": # izquierda, derecha, izquierda, derecha: la última cae detrás de vos
			for k in 4:
				_marca(e, a, golpes, &"circle", base + dir * (0.9 + 1.05 * k) + lado * (0.55 if k % 2 == 0 else -0.55), dir, 0.8, 0.0, 0.05 + 0.17 * k, 0.6)
		&"ras": # la taza boca abajo muerde alrededor y los cascos saltan a las ocho puntas
			_marca(e, a, golpes, &"circle", base, dir, 1.7, 0.0, 0.05, 0.75)
			for k in 8:
				_marca(e, a, golpes, &"circle", base + dir.rotated(Vector3.UP, TAU * k / 8.0) * 2.35, dir, 0.75, 0.0, 0.45, 0.6)
		&"alcuza": # sirve de lejos a cerca un chorro de aceite prendido, y lo servido queda ardiendo
			for k in 3:
				C._area(e, a, base + dir * (3.2 - 1.0 * k), 0.08 + 0.14 * k, 0.55, {"radius": 1.05 - 0.25 * k, "linger": 1.5, "tick": 0.75, "knockback": 0.0})
		&"arena": # muerde, deja caer la arena, y la segunda dentellada es más larga y más ancha
			_marca(e, a, golpes, &"cone", base, dir, 2.4, 70.0, 0.05, 0.6)
			V._later(e, 0.35, func() -> void: _marca(e, a, golpes, &"cone", base, V._dir(e, C._ahora(e, a, locked)), 3.6, 110.0, 0.6, 0.9))
		&"silbo": # el silbo sale por los dos agujeros y se cruza adelante: a los costados del pico no suena
			for s: float in [-1.0, 1.0]:
				_marca(e, a, golpes, &"line", base + lado * s * 0.5, dir.rotated(Vector3.UP, deg_to_rad(13.0 * s)), reach + 1.0, 1.1, 0.08, 0.9)
		&"canto": # de canto es un hilo; después se acuesta hacia el lado para el que te corriste
			_marca(e, a, golpes, &"line", base, dir, 3.6, 0.6, 0.05, 0.7)
			V._later(e, 0.22, func() -> void:
				var s := 1.0 if (C._ahora(e, a, locked) - base).dot(lado) >= 0.0 else -1.0
				_marca(e, a, golpes, &"line", base + dir * 0.6 + lado * s * 0.95, dir, 3.0, 1.9, 0.5, 0.9))
		&"platillos": # baja el platillo del lado que pesás más; el otro sube con todo
			var s := 1.0 if (C._ahora(e, a, locked) - base).dot(lado) >= 0.0 else -1.0
			_marca(e, a, golpes, &"circle", base + dir * 1.6 + lado * s * 1.25, dir, 1.35, 0.0, 0.08, 0.7)
			C._area(e, a, base + dir * 1.6 - lado * s * 1.25, 0.5, 0.7, {"radius": 1.35, "knockback": 8.0})
		&"motas": # revienta en tres motas que le dan la vuelta al cuerpo
			for k in 5:
				for j in 3:
					_marca(e, a, golpes, &"circle", base + dir.rotated(Vector3.UP, TAU * j / 3.0 - deg_to_rad(26.0) * k) * 1.8, dir, 0.7, 0.0, 0.05 + 0.13 * k, 0.55)
		&"eco": # el cetro pega donde estabas: anota tres instantes y los cobra tarde
			for k in 3:
				V._later(e, 0.02 + 0.22 * k, func() -> void:
					var p := C._ahora(e, a, locked)
					_rayo(e, a, p + Vector3.UP * 2.4, p, 0.04)
					_marca(e, a, golpes, &"circle", p, dir, 0.95, 0.0, 0.55, 0.65))
		&"pliegue": # se pliega de lejos a cerca: hay que meterse donde ya dobló
			for k in 3:
				_marca(e, a, golpes, &"line", base + dir * (2.3 - 1.1 * k), dir, 1.15, 3.4, 0.05 + 0.24 * k, 0.65)
		&"manivela": # media vuelta de hierro al rojo de derecha a izquierda; se esquiva contra el giro
			for k in 5:
				_marca(e, a, golpes, &"circle", base + dir.rotated(Vector3.UP, deg_to_rad(-90.0 + 45.0 * k)) * 1.8, dir, 1.0, 0.0, 0.05 + 0.11 * k, 0.7)
		&"pisoton": # se sienta encima; el mosto salta en anillo y el que ya entró no se moja
			_marca(e, a, golpes, &"circle", base, dir, 2.1, 0.0, 0.05, 0.8)
			_marca(e, a, golpes, &"circle", base, dir, 3.6, 0.0, 0.55, 0.65, 2.1)

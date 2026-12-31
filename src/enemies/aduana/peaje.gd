extends RefCounted
## Los cuarenta golpes de la Aduana del Olvido (Dimensión del Vacío): dos por especie, uno de cerca que sale del cuerpo y uno
## grande que es un control de paso, ninguno repetido. En data: "shape": &"peaje", "fx": cuál.
## La aduana cobra por líneas: violeta es lo que se cobra (cruzar o quedarse), dorado es la ventanilla abierta.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco
const ORO := Color("ffbd48")
const VIOLETA := Color("d787ff")

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"marea": _marea(e, a, locked)
		&"desfile": _desfile(e, a, locked)
		&"catalogo": _catalogo(e, a, locked)
		&"cerrojo": _cerrojo(e, a, locked)
		&"frontera": _frontera(e, a, locked)
		&"huso": _huso(e, a, locked)
		&"anden": _anden(e, a, locked)
		&"surco": _surco(e, a, locked)
		&"rastro": _rastro(e, a, locked)
		&"bucle": _bucle(e, a, locked)
		&"cerradura": _cerradura(e, a, locked)
		&"visado": _visado(e, a, locked)
		&"estribillo": _estribillo(e, a, locked)
		&"expulsion": _expulsion(e, a, locked)
		&"incendio": _incendio(e, a, locked)
		&"bolsillo": _bolsillo(e, a, locked)
		&"juramento": _juramento(e, a, locked)
		&"retorno": _retorno(e, a, locked)
		&"pasillo": _pasillo(e, a, locked)
		&"ropa": _ropa(e, a, locked)
		_: _de_cerca(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var dir := V._flat(to)
	var base := e.global_position
	var at := V._clamped(e, a, base + dir)
	match StringName(a.fx):
		# Los grandes: el terreno que va a quedar bajo control.
		&"marea": return Telegraph.spawn(e, &"line", base, dir, reach, 11.0, col, w)
		&"desfile": return Telegraph.spawn(e, &"line", base + dir.normalized() * 1.2, dir, 7.6, 9.0, col, w)
		&"catalogo": return Telegraph.spawn(e, &"line", at - dir.normalized() * 3.0, dir, 6.0, 8.2, col, w)
		&"cerrojo": return Telegraph.spawn(e, &"line", at - dir.normalized() * 3.0, dir, 6.0, 6.0, col, w)
		&"frontera": return Telegraph.spawn(e, &"line", base, dir, reach, 0.6, col, w)
		&"huso": return Telegraph.spawn(e, &"circle", base, dir, 7.5, 0.0, col, w)
		&"anden": return Telegraph.spawn(e, &"cone", base, dir, reach, 60.0, col, w)
		&"surco": return Telegraph.spawn(e, &"circle", base, dir, 2.0, 0.0, col, w)
		&"rastro": return Telegraph.spawn(e, &"circle", at, dir, 3.2, 0.0, col, w)
		&"bucle": return Telegraph.spawn(e, &"line", at - C._lado(dir.normalized()) * 3.8, C._lado(dir), 7.6, 3.4, col, w)
		&"cerradura": return Telegraph.spawn(e, &"cone", base, dir, reach, 130.0, col, w)
		&"visado": return Telegraph.spawn(e, &"line", at - dir.normalized() * 2.0 - C._lado(dir.normalized()) * 4.5, C._lado(dir), 9.0, 0.7, col, w)
		&"estribillo": return Telegraph.spawn(e, &"line", at - dir.normalized() * 3.0, dir, 8.0, 9.0, col, w)
		&"expulsion": return Telegraph.spawn(e, &"circle", base, dir, 3.2, 0.0, col, w)
		&"incendio": return Telegraph.spawn(e, &"circle", at, dir, 4.6, 0.0, col, w)
		&"bolsillo": return Telegraph.spawn(e, &"line", at - dir.normalized() * 2.4, dir, 4.8, 4.8, col, w)
		&"juramento": return Telegraph.spawn(e, &"line", base, dir, reach, 1.6, col, w)
		&"retorno": return Telegraph.spawn(e, &"circle", at, dir, 5.0, 0.0, col, w)
		&"pasillo": return Telegraph.spawn(e, &"line", at - dir.normalized() * 3.5, dir, 7.0, 7.0, col, w)
		&"ropa": return Telegraph.spawn(e, &"circle", base, dir, 8.0, 0.0, col, w)
		# Los de cerca: la forma del miembro que pega.
		&"salpicon": return Telegraph.spawn(e, &"cone", base, dir, reach, 80.0, col, w)
		&"ojal": return Telegraph.spawn(e, &"circle", at, dir, 1.7, 0.0, col, w)
		&"ordinal": return Telegraph.spawn(e, &"line", base, dir, 2.0, 3.0, col, w)
		&"grillete": return Telegraph.spawn(e, &"cone", base, dir, reach, 180.0, col, w)
		&"timbre": return Telegraph.spawn(e, &"line", base, dir, reach, 3.2, col, w)
		&"hebra": return Telegraph.spawn(e, &"line", base, dir, reach, 0.8, col, w)
		&"vacante": return Telegraph.spawn(e, &"line", at - C._lado(dir.normalized()) * 2.6, C._lado(dir), 5.2, 1.6, col, w)
		&"pua": return Telegraph.spawn(e, &"cone", base, dir, reach, 56.0, col, w)
		&"mordida": return Telegraph.spawn(e, &"line", base, dir, reach, 1.4, col, w)
		&"punto": return Telegraph.spawn(e, &"circle", at, dir, 0.9, 0.0, col, w)
		&"doble_vuelta": return Telegraph.spawn(e, &"cone", base, dir, reach, 200.0, col, w)
		&"folio": return Telegraph.spawn(e, &"line", at - dir.normalized() * 1.8, dir, 3.6, 3.6, col, w)
		&"sincopa": return Telegraph.spawn(e, &"line", base - C._lado(dir.normalized()) * 2.6, C._lado(dir), 5.2, 2.2, col, w)
		&"edicto": return Telegraph.spawn(e, &"line", base, dir, reach, 3.0, col, w)
		&"coletazo": return Telegraph.spawn(e, &"cone", base, -dir, reach, 160.0, col, w)
		&"puntada": return Telegraph.spawn(e, &"line", base, dir, reach, 1.8, col, w)
		&"perjurio": return Telegraph.spawn(e, &"cone", base, dir, reach, 110.0, col, w)
		&"barra": return Telegraph.spawn(e, &"circle", base, dir, reach, 0.0, col, w)
		&"codazo": return Telegraph.spawn(e, &"line", base - C._lado(dir.normalized()) * 2.8, C._lado(dir), 5.6, 1.5, col, w)
		&"broche": return Telegraph.spawn(e, &"cone", base, dir, reach, 90.0, col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.5, 0.0, col, w)


# --- Con qué se cobra ---

## Avisa una franja que sale de `desde` y a los `espera` segundos le cobra a quien esté pisándola.
static func _franja(e: Enemy, a: Dictionary, desde: Vector3, dir: Vector3, largo: float, ancho: float, espera: float, mult: float, col := VIOLETA) -> void:
	Telegraph.spawn(e, &"line", desde, dir, largo, ancho, col, espera, true)
	V._later(e, espera, func() -> void:
		var color := EnemyFx.color(StringName(a.element))
		for k in 3:
			EnemyFx.burst(e, desde + dir * largo * (k + 0.5) / 3.0 + Vector3.UP * 0.2, color, 10, 3.0)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - desde
			var x := d.dot(dir)
			if x >= 0.0 and x <= largo and absf(d.dot(C._lado(dir))) <= ancho * 0.5 and absf(d.y) < 2.4:
				EnemyAttacks.strike(e, a, c, mult))

## Lo mismo con una porción de círculo de `angulo` grados.
static func _porcion(e: Enemy, a: Dictionary, centro: Vector3, dir: Vector3, radio: float, angulo: float, espera: float, mult: float) -> void:
	Telegraph.spawn(e, &"cone", centro, dir, radio, angulo, VIOLETA, espera, true)
	V._later(e, espera, func() -> void:
		EnemyFx.burst(e, centro + dir * radio * 0.6 + Vector3.UP * 0.2, EnemyFx.color(StringName(a.element)), 16, 4.0)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - centro
			var plano := V._flat(d)
			if plano.length() <= radio and absf(d.y) < 2.4 and (plano.length() < 0.4 or rad_to_deg(dir.angle_to(plano)) <= angulo * 0.5):
				EnemyAttacks.strike(e, a, c, mult))

## Y con un anillo: del radio `r0` al `r1`.
static func _anillo(e: Enemy, a: Dictionary, centro: Vector3, r0: float, r1: float, espera: float, mult: float) -> void:
	Telegraph.spawn(e, &"circle", centro, Vector3.FORWARD, r1, 0.0, VIOLETA, espera, true)
	if r0 > 0.0:
		Telegraph.spawn(e, &"circle", centro, Vector3.FORWARD, r0, 0.0, ORO, espera, true)
	V._later(e, espera, func() -> void:
		for k in 8:
			EnemyFx.burst(e, _ronda(centro, TAU * k / 8.0, (r0 + r1) * 0.5) + Vector3.UP * 0.2, EnemyFx.color(StringName(a.element)), 8, 4.0)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - centro
			var r := V._flat(d).length()
			if r >= r0 and r <= r1 and absf(d.y) < 2.4:
				EnemyAttacks.strike(e, a, c, mult))

## La barrera de la aduana: anota de qué lado está cada uno y, cuando se levanta, le cobra al que la cruzó.
## `medio` es la mitad del largo; `cobrados` se comparte entre barreras del mismo control para no cobrar dos veces.
static func _barrera(e: Enemy, a: Dictionary, origen: Vector3, normal: Vector3, medio: float, espera: float, cobrados: Dictionary, mult: float) -> void:
	var lado := C._lado(normal)
	var antes := {}
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		antes[c.uid] = c.world_position()
	Telegraph.spawn(e, &"line", origen - lado * medio, lado, medio * 2.0, 0.5, VIOLETA, espera, true)
	var barra := func() -> void:
		EnemyAttacks.beam_visual(e, origen - lado * medio + Vector3.UP * 0.9, origen + lado * medio + Vector3.UP * 0.9, StringName(a.element), 0.05)
	barra.call()
	V._later(e, espera * 0.5, barra)
	V._later(e, espera, func() -> void:
		barra.call()
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			if not antes.has(c.uid) or cobrados.has(c.uid):
				continue
			var inicio: Vector3 = antes[c.uid] - origen
			var fin := c.world_position() - origen
			var x := inicio.dot(normal)
			var y := fin.dot(normal)
			if x * y >= 0.0:
				continue
			var cruce := inicio.lerp(fin, x / (x - y))
			if absf(cruce.dot(lado)) <= medio and absf(cruce.y) < 2.4:
				cobrados[c.uid] = true
				EnemyAttacks.strike(e, a, c, mult))

## Brazos que giran sobre `centro` de a `paso` grados, entre los radios `r0` y `r1`. Cada uno paga una sola vez.
static func _molinete(e: Enemy, a: Dictionary, centro: Vector3, desde: float, paso: float, vueltas: int, arranque: float, ritmo: float, r0: float, r1: float, brazos: int, mult: float) -> void:
	var cobrados := {}
	for k in vueltas:
		V._later(e, arranque + ritmo * k, func() -> void:
			var ang := desde + deg_to_rad(paso) * k
			for b in brazos:
				var suyo := ang + TAU * b / brazos
				EnemyAttacks.beam_visual(e, _ronda(centro, suyo, r0) + Vector3.UP * 0.7, _ronda(centro, suyo, r1) + Vector3.UP * 0.7, StringName(a.element), 0.05)
				for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
					var d := c.world_position() - centro
					var plano := V._flat(d)
					if cobrados.has(c.uid) or plano.length() < r0 or plano.length() > r1 or absf(d.y) > 2.4:
						continue
					if absf(angle_difference(suyo, _rumbo(plano))) <= deg_to_rad(absf(paso)) * 0.6:
						cobrados[c.uid] = true
						EnemyAttacks.strike(e, a, c, mult))

## Punto de un círculo acostado alrededor de `at`.
static func _ronda(at: Vector3, ang: float, r: float) -> Vector3:
	return at + Vector3.FORWARD.rotated(Vector3.UP, ang) * r

## El ángulo que usa _ronda para ir en la dirección `v`.
static func _rumbo(v: Vector3) -> float:
	return atan2(-v.x, -v.z)


# --- Los controles ---

## Aguatero: la marea de tinta avanza de pared a pared. Hay un renglón seco, y es el único por donde se pasa.
static func _marea(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var base := e.global_position
	var seco := randf_range(-2.6, 2.6)
	var mojados := {}
	Telegraph.spawn(e, &"line", base + lado * seco, dir, float(a.range), 2.2, ORO, 2.4, true)
	for k in 9:
		var x := 1.2 + 1.2 * k
		V._later(e, 0.55 + 0.2 * k, func() -> void:
			var fila := base + dir * x + Vector3.UP * 0.35
			EnemyAttacks.beam_visual(e, fila - lado * 5.5, fila + lado * (seco - 1.1), &"arcano", 0.16)
			EnemyAttacks.beam_visual(e, fila + lado * (seco + 1.1), fila + lado * 5.5, &"arcano", 0.16)
			for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
				var d := c.world_position() - base
				var y := d.dot(lado)
				if not mojados.has(c.uid) and absf(d.dot(dir) - x) <= 0.75 and absf(y) <= 5.5 and absf(y - seco) > 1.1 and absf(d.y) < 1.8:
					mojados[c.uid] = true
					EnemyAttacks.strike(e, a, c))

## Botón: cuatro abrigos cruzan en fila, uno por carril, cada uno para el lado contrario del anterior. Se pasa entre manga y manga.
static func _desfile(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	for k in 4:
		var carril := e.global_position + dir * (2.2 + 1.9 * k)
		var va := 1.0 if k % 2 == 0 else -1.0
		Telegraph.spawn(e, &"line", carril - lado * 4.5, lado, 9.0, 0.3, VIOLETA, 0.5 + 0.3 * k, true)
		for j in 6:
			C._area(e, a, carril + lado * va * (1.7 * j - 4.25), 0.45 + 0.3 * k + 0.17 * j, 0.55, {"radius": 0.95})

## Búho: tres cajones y uno solo queda abierto. Cuando lo encontraste, cambia el criterio del índice.
static func _catalogo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var at := V._clamped(e, a, locked) - dir * 3.0
	var orden := [-1.0, 0.0, 1.0]
	orden.shuffle()
	for vez in 2:
		var abierto: float = orden[vez]
		V._later(e, 0.05 + 1.15 * vez, func() -> void:
			for s: float in [-1.0, 0.0, 1.0]:
				var cajon := at + C._lado(dir) * s * 2.75
				if s == abierto:
					Telegraph.spawn(e, &"line", cajon, dir, 6.0, 2.5, ORO, 1.05, true)
				else:
					_franja(e, a, cajon, dir, 6.0, 2.6, 1.05, 0.9))

## Candado: cierra una celda alrededor del blanco. Salir se cobra; quedarse en el medio, donde cae el pestillo, también.
static func _cerrojo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var at := V._clamped(e, a, locked)
	var cobrados := {}
	for k in 4:
		var normal := dir.rotated(Vector3.UP, TAU * k / 4.0)
		_barrera(e, a, at + normal * 3.0, normal, 3.0, 1.7, cobrados, 0.8)
	V._later(e, 0.7, func() -> void: EnemyAttacks.beam_visual(e, at + Vector3.UP * 6.0, at + Vector3.UP * 1.5, StringName(a.element), 0.14))
	C._area(e, a, at, 1.7, 1.1, {"radius": 1.75, "knockback": 0.0})

## Cangrejo: dos provincias y una frontera que pasa por tus pies. Sella una, después la otra: se cruza justo entre sello y sello.
static func _frontera(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var base := e.global_position
	var primero := 1.0 if randf() < 0.5 else -1.0
	EnemyAttacks.beam_visual(e, base + Vector3.UP * 0.3, base + dir * float(a.range) + Vector3.UP * 0.3, StringName(a.element), 0.06)
	_franja(e, a, base + lado * primero * 2.3, dir, float(a.range), 4.4, 0.85, 0.85)
	V._later(e, 0.55, func() -> void: _franja(e, a, base - lado * primero * 2.3, dir, float(a.range), 4.4, 1.05, 0.85))

## Canilla: el hilo sale del carrete y gira al revés de las agujas. Pegado al eje no pasa nunca.
static func _huso(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var base := e.global_position
	var detras := _rumbo(-V._dir(e, locked))
	Telegraph.spawn(e, &"circle", base, Vector3.FORWARD, 1.7, 0.0, ORO, 2.6, true)
	_molinete(e, a, base, detras, 15.0, 24, 0.35, 0.095, 1.7, 7.5, 1, 1.0)

## Farol: ilumina tres lugares vacíos y apaga uno. Paga todo el que no esté parado en la luz cuando el tren no llega.
static func _anden(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked))
	var apagado := randi() % 3
	for k in 3:
		var sitio := _ronda(at, desde + TAU * (k + 0.25) / 3.0, 3.0)
		Telegraph.spawn(e, &"circle", sitio, Vector3.FORWARD, 1.8, 0.0, ORO, 0.75 if k == apagado else 1.7, true)
		EnemyAttacks.beam_visual(e, e.cast_point(), sitio + Vector3.UP * 0.2, &"fuego", 0.08)
	V._later(e, 1.7, func() -> void:
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var pos := c.world_position()
			var alumbrado := pos.distance_to(e.global_position) > float(a.range) + 2.0
			for k in 3:
				alumbrado = alumbrado or (k != apagado and V._flat(pos - _ronda(at, desde + TAU * (k + 0.25) / 3.0, 3.0)).length() <= 1.9)
			if not alumbrado:
				EnemyFx.burst(e, pos + Vector3.UP * 0.4, VIOLETA, 20, 4.0)
				EnemyAttacks.strike(e, a, c))

## Gramófono: el surco se abre desde la púa y vuelve. En cada vuelta falta un pedazo, y el pedazo se va corriendo.
static func _surco(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var base := e.global_position
	var falta := _rumbo(V._dir(e, locked)) - 0.6
	for k in 10:
		var r := 1.8 + 1.7 * (k if k < 5 else 9 - k)
		var hueco := falta + 0.24 * k
		V._later(e, 0.3 + 0.26 * k, func() -> void:
			for j in 7:
				var de := hueco + 0.42 + (TAU - 0.84) * j / 7.0
				EnemyAttacks.beam_visual(e, _ronda(base, de, r) + Vector3.UP * 0.4, _ronda(base, de + (TAU - 0.84) / 7.0, r) + Vector3.UP * 0.4, StringName(a.element), 0.07)
			for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
				var d := c.world_position() - base
				var plano := V._flat(d)
				if absf(plano.length() - r) <= 0.6 and absf(d.y) < 1.8 and absf(angle_difference(hueco, _rumbo(plano))) > 0.42:
					EnemyAttacks.strike(e, a, c, 0.7))

## Lebrel: corre alrededor del blanco dejando lacre. El círculo se cierra menos por donde empezó, y al final alguien apoya el sello.
static func _rastro(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var puerta := _rumbo(-V._dir(e, locked))
	var antes := {}
	Telegraph.spawn(e, &"line", _ronda(at, puerta, 1.6), Vector3.FORWARD.rotated(Vector3.UP, puerta), 3.0, 2.0, ORO, 2.6, true)
	for k in 10:
		var de := puerta + 0.38 + (TAU - 0.76) * k / 10.0
		V._later(e, 0.05 + 0.08 * k, func() -> void:
			C._area(e, a, _ronda(at, de + 0.27, 3.2), 0.15, 0.2, {"radius": 0.45, "linger": 1.6, "tick": 0.8, "knockback": 0.0})
			EnemyAttacks.beam_visual(e, _ronda(at, de, 3.2) + Vector3.UP * 0.2, _ronda(at, de + 0.55, 3.2) + Vector3.UP * 0.2, &"fuego", 0.06))
	V._later(e, 0.95, func() -> void:
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			antes[c.uid] = V._flat(c.world_position() - at).length() < 3.2)
	V._later(e, 2.55, func() -> void:
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var plano := V._flat(c.world_position() - at)
			if antes.has(c.uid) and antes[c.uid] != (plano.length() < 3.2) and absf(angle_difference(puerta, _rumbo(plano))) > 0.55:
				EnemyAttacks.strike(e, a, c, 0.7))
	C._area(e, a, at, 2.6, 1.1, {"radius": 2.9})

## Mosca: firma con un ocho acostado. Adentro de los lazos no hay tinta, hasta que rellena uno y después el otro.
static func _bucle(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var at := V._clamped(e, a, locked)
	var lado := C._lado(dir)
	for k in 20:
		var t := TAU * k / 20.0
		C._area(e, a, at + lado * sin(t) * 3.8 + dir * sin(t) * cos(t) * 3.4, 0.25 + 0.07 * k, 0.4, {"radius": 0.55})
	for k in 2:
		C._area(e, a, at + lado * (2.3 if k == 0 else -2.3), 1.95 + 0.55 * k, 0.9, {"radius": 1.5})

## Ordenador: cinco puertas en abanico. Las va cerrando de a un golpe de llave y sin orden; queda abierta la última.
static func _cerradura(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var base := e.global_position
	var puertas := [-2, -1, 0, 1, 2]
	puertas.shuffle()
	for k in 5:
		var hoja := dir.rotated(Vector3.UP, deg_to_rad(26.0 * int(puertas[k])))
		if k == 4:
			Telegraph.spawn(e, &"cone", base, hoja, float(a.range), 26.0, ORO, 2.3, true)
		else:
			_porcion(e, a, base, hoja, float(a.range), 26.0, 0.7 + 0.45 * k, 0.75)

## Pasaporte: sello de entrada y sello de salida. Primero hay que cruzar la línea hacia él, y después desandarla.
static func _visado(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var linea := V._clamped(e, a, locked) - dir * 1.4
	EnemyAttacks.beam_visual(e, linea - C._lado(dir) * 4.5 + Vector3.UP * 0.4, linea + C._lado(dir) * 4.5 + Vector3.UP * 0.4, StringName(a.element), 0.07)
	_franja(e, a, linea, dir, 6.0, 9.0, 1.1, 0.8)
	V._later(e, 1.15, func() -> void:
		EnemyAttacks.beam_visual(e, linea - C._lado(dir) * 4.5 + Vector3.UP * 0.4, linea + C._lado(dir) * 4.5 + Vector3.UP * 0.4, StringName(a.element), 0.07)
		_franja(e, a, linea, -dir, 6.0, 9.0, 1.1, 0.8))

## Polilla: el piso suena por renglones, pares e impares. Se comió una pausa del medio, así que el tercero entra tarde y repetido.
static func _estribillo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var at := V._clamped(e, a, locked) - dir * 2.0 - lado * 4.5
	var compas := [[0.5, 0], [1.0, 1], [2.05, 1], [2.55, 0]]
	for q: Array in compas:
		var golpe: float = q[0]
		var par: int = q[1]
		V._later(e, golpe - 0.45, func() -> void:
			for k in 2:
				_franja(e, a, at + dir * 2.0 * (par + 2 * k), lado, 9.0, 1.9, 0.45, 0.6))

## Prefecto: expulsa por jurisdicciones, de adentro para afuera. Correr no alcanza: hay que volver a entrar a la que ya selló.
static func _expulsion(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var base := e.global_position
	var bordes := [0.0, 3.2, 5.9, 8.8]
	for k in 3:
		var r0: float = bordes[k]
		var r1: float = bordes[k + 1]
		V._later(e, 0.05 + 0.75 * k, func() -> void: _anillo(e, a, base, r0, r1, 0.8, 0.85))
	V._later(e, 2.5, func() -> void: C._area(e, a, C._ahora(e, a, locked), 0.7, 1.1, {"radius": 1.6}))

## Salamandra: quema tres carpetas de cuatro. Las tapas se prenden antes, así que hay que elegir carpeta y aguantar adentro.
static func _incendio(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var salvada := randi() % 4
	for k in 4:
		var tapa := dir.rotated(Vector3.UP, TAU * k / 4.0)
		for j in 3:
			C._area(e, a, at + tapa * (1.2 + 1.4 * j), 1.05, 0.35, {"radius": 0.7, "linger": 1.3, "tick": 0.6, "knockback": 0.0})
		var hoja := dir.rotated(Vector3.UP, TAU * (k + 0.5) / 4.0)
		if k == salvada:
			Telegraph.spawn(e, &"cone", at, hoja, 4.6, 84.0, ORO, 2.0, true)
		else:
			_porcion(e, a, at, hoja, 4.6, 84.0, 2.0, 1.0)

## Sastre: cose un bolsillo de tres costuras. El fondo chupa; la boca queda del lado del sastre, y por ahí hay que salir.
static func _bolsillo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var at := V._clamped(e, a, locked)
	var cobrados := {}
	_barrera(e, a, at + lado * 2.4, lado, 2.4, 1.6, cobrados, 0.6)
	_barrera(e, a, at - lado * 2.4, lado, 2.4, 1.6, cobrados, 0.6)
	_barrera(e, a, at + dir * 2.4, dir, 2.4, 1.6, cobrados, 0.6)
	Telegraph.spawn(e, &"line", at - dir * 2.4, -dir, 2.2, 3.6, ORO, 1.8, true)
	for k in 2:
		C._area(e, a, at + dir * 1.2, 0.5 + 0.55 * k, 0.12, {"radius": 2.4, "pull": 5.0, "knockback": 0.0})
	_franja(e, a, at - dir * 2.4, dir, 4.8, 4.8, 1.8, 1.05)

## Testigo: jura una cosa y la contraria. Los dos lados son falso testimonio; se salva el que pisa la línea, y enseguida la línea también.
static func _juramento(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var base := e.global_position
	Telegraph.spawn(e, &"line", base, dir, float(a.range), 1.7, ORO, 0.95, true)
	for s: float in [-1.0, 1.0]:
		_franja(e, a, base + C._lado(dir) * s * 3.15, dir, float(a.range), 4.6, 1.0, 0.85)
	V._later(e, 1.05, func() -> void: _franja(e, a, base, dir, float(a.range), 1.9, 0.75, 1.0))

## Torniquete: planta el molinete en los pies del blanco. Se sale girando con él; al que va a contramano lo barre.
static func _retorno(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked)) + PI / 4.0
	C._area(e, a, at, 0.55, 0.5, {"radius": 1.0})
	for k in 4:
		Telegraph.spawn(e, &"line", at, Vector3.FORWARD.rotated(Vector3.UP, desde + TAU * k / 4.0), 5.0, 0.4, VIOLETA, 0.7, true)
	_molinete(e, a, at, desde, -9.0, 16, 0.7, 0.13, 0.9, 5.0, 4, 0.95)

## Ujier: dobla el pasillo. Las dos paredes se arriman paso a paso hasta tocarse; las puntas quedan abiertas.
static func _pasillo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var at := V._clamped(e, a, locked) - dir * 3.5
	for k in 4:
		var x := 3.2 - 1.05 * k
		for s: float in [-1.0, 1.0]:
			var pared := at + C._lado(dir) * s * x
			V._later(e, 0.05 + 0.42 * k, func() -> void:
				EnemyAttacks.beam_visual(e, pared + Vector3.UP * 1.2, pared + dir * 7.0 + Vector3.UP * 1.2, StringName(a.element), 0.05)
				_franja(e, a, pared, dir, 7.0, 1.1, 0.5, 0.6))

## Valija: abre la tapa y se lleva puesto lo que haya cerca. La ropa ajena cae afuera; la línea que importa es el alcance de la tapa.
static func _ropa(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var base := e.global_position
	var desde := _rumbo(V._dir(e, locked))
	for k in 3:
		C._area(e, a, base, 0.35 + 0.5 * k, 0.12, {"radius": 7.5, "pull": 6.0, "knockback": 0.0})
	for k in 5:
		C._area(e, a, _ronda(base, desde + TAU * (k + 0.5) / 5.0, 5.4), 0.9 + 0.14 * k, 0.5, {"radius": 1.1})
	V._later(e, 1.0, func() -> void: _anillo(e, a, base, 0.0, 3.4, 1.0, 1.15))


# --- De cerca ---

static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var base := e.global_position
	var at := V._clamped(e, a, locked)
	var reach := float(a.get("range", 3.0))
	match StringName(a.fx):
		&"salpicon": # vuelca un balde: tres manchas en abanico, la del medio llega más lejos y se queda
			for k in 3:
				var tiro := dir.rotated(Vector3.UP, deg_to_rad(28.0 * (k - 1)))
				C._area(e, a, base + tiro * (reach if k == 1 else reach * 0.65), 0.08 + 0.09 * k, 0.7, {"radius": 0.95, "linger": 1.5 if k == 1 else 0.0, "tick": 0.7})
		&"ojal": # la aguja entra por los cuatro agujeros, en cruz: primero una diagonal, después la otra, y el nudo en el medio
			for k in 4:
				var ojo := _ronda(at, _rumbo(dir) + PI / 4.0 + PI * k + (PI / 2.0 if k > 1 else 0.0), 1.05)
				C._area(e, a, ojo, 0.1 if k < 2 else 0.5, 0.6, {"radius": 0.7})
			C._area(e, a, at, 0.9, 0.6, {"radius": 0.6})
		&"ordinal": # primera, segunda y tercera: cada garra llega un poco más lejos que la anterior
			for k in 3:
				_franja(e, a, base + lado * (k - 1) * 1.0, dir, 1.8 + 0.8 * k, 0.9, 0.08 + 0.22 * k, 0.6)
		&"grillete": # el arco cae como una herradura; pegado al candado no toca
			for k in 7:
				C._area(e, a, _ronda(base, _rumbo(dir) + deg_to_rad(30.0 * (k - 3)), reach * 0.85), 0.06, 0.9, {"radius": 0.75})
		&"timbre": # sello izquierdo, sello derecho, y los dos encima del mismo renglón
			for s: float in [-1.0, 1.0]:
				C._area(e, a, base + dir * 1.8 + lado * s * 1.1, 0.1 if s < 0.0 else 0.4, 0.6, {"radius": 0.95})
			C._area(e, a, base + dir * 2.4, 0.85, 0.8, {"radius": 1.2})
		&"hebra": # engancha y recoge: el tirón trae, y lo que duele es llegar
			EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3.UP * 0.8, &"arcano", 0.03)
			_franja(e, a, base, dir, reach, 0.9, 0.08, 0.35)
			C._area(e, a, base + dir * 0.8, 0.15, 0.1, {"radius": reach, "pull": 7.0, "knockback": 0.0})
			C._area(e, a, base + dir * 1.2, 0.7, 0.8, {"radius": 1.3})
		&"vacante": # alumbra los dos costados, donde todavía no hay nadie: esquivar de lado es lo que esperaba. Después apunta al que se quedó
			for s: float in [-1.0, 1.0]:
				EnemyAttacks.beam_visual(e, e.cast_point(), at + lado * s * 1.9, &"fuego", 0.05)
				C._area(e, a, at + lado * s * 1.9, 0.12, 0.95, {"radius": 1.15})
			C._area(e, a, at, 0.8, 0.7, {"radius": 0.75})
		&"pua": # raya tres veces: a un lado, al otro, y derecho al medio
			for k in 3:
				_franja(e, a, base, dir.rotated(Vector3.UP, deg_to_rad([-22.0, 22.0, 0.0][k])), reach, 0.7, 0.06 + 0.2 * k, 0.55)
		&"mordida": # muerde donde estabas y después huele dónde estás: la segunda firma es la que vale
			_franja(e, a, base, dir, reach, 1.4, 0.05, 0.6)
			V._later(e, 0.35, func() -> void: C._area(e, a, C._ahora(e, a, locked), 0.35, 0.7, {"radius": 0.9}))
		&"punto": # puntos suspensivos y punto final: los dos primeros avisan, el tercero es la picada
			for k in 3:
				C._area(e, a, base + (at - base) * (k + 1) / 3.0, 0.08 + 0.24 * k, 0.35 if k < 2 else 1.2, {"radius": 0.4 if k < 2 else 0.95})
		&"doble_vuelta": # media vuelta de llave para acá y media para allá
			for k in 2:
				var mano := dir.rotated(Vector3.UP, deg_to_rad(50.0 if k == 0 else -50.0))
				_porcion(e, a, base, mano, reach, 100.0, 0.08 + 0.42 * k, 0.75)
		&"folio": # dos cortes de papel que se cruzan en el blanco: finos y larguísimos
			for s: float in [-1.0, 1.0]:
				var filo := dir.rotated(Vector3.UP, deg_to_rad(45.0 * s))
				_franja(e, a, at - filo * 2.6, filo, 5.2, 0.55, 0.1 if s < 0.0 else 0.28, 0.75)
		&"sincopa": # las dos alas, el silencio, y el polvo cuando ya bajaste la guardia
			for s: float in [-1.0, 1.0]:
				C._area(e, a, base + dir * 0.7 + lado * s * 1.7, 0.06, 0.55, {"radius": 1.2})
			C._area(e, a, base + dir * 1.8, 0.95, 0.8, {"radius": 1.5, "linger": 1.2, "tick": 0.6})
		&"edicto": # apoya el sello del cargo sobre un pliego entero, y el pliego se vuelve a sellar a lo ancho
			_franja(e, a, base, dir, reach, 2.2, 0.06, 0.8)
			_franja(e, a, base + dir * reach * 0.8 - lado * 2.4, lado, 4.8, 1.3, 0.55, 0.7)
		&"coletazo": # la cola arranca de atrás y da la vuelta por los costados dejando ceniza
			_porcion(e, a, base, -dir, reach, 120.0, 0.05, 0.8)
			for s: float in [-1.0, 1.0]:
				C._area(e, a, base + lado * s * reach * 0.7, 0.3, 0.6, {"radius": 1.0, "linger": 1.4, "tick": 0.7})
			_porcion(e, a, base, dir, reach, 70.0, 0.55, 0.7)
		&"puntada": # pespunte en zigzag que avanza; la primera puntada es falsa y no pincha
			Telegraph.spawn(e, &"circle", base + dir * 0.9 + lado * 0.6, dir, 0.55, 0.0, VIOLETA, 0.12, true)
			for k in 5:
				C._area(e, a, base + dir * (0.9 + 0.65 * k) + lado * (0.6 if k % 2 == 1 else -0.6), 0.15 + 0.13 * k, 0.45, {"radius": 0.6})
		&"perjurio": # jura de frente con la mano en alto y la bofetada llega por la espalda
			_porcion(e, a, base, dir, reach, 110.0, 0.06, 0.7)
			_franja(e, a, at + dir * 1.6 + lado * 1.6, -lado, 3.2, 1.8, 0.45, 0.75)
		&"barra": # cuatro brazos, cuatro cuartos: la barra pasa por todos en orden y sigue de largo
			for k in 5:
				_porcion(e, a, base, dir.rotated(Vector3.UP, TAU * -k / 4.0), reach, 88.0, 0.05 + 0.17 * k, 0.6)
		&"codazo": # abre los codos para hacerse lugar y recién entonces da el paso al frente
			for s: float in [-1.0, 1.0]:
				_franja(e, a, base + lado * s * 0.4, lado * s, 2.4, 1.4, 0.06, 0.6)
			_franja(e, a, base + dir * 0.6, dir, reach, 1.2, 0.5, 0.85)
		&"broche": # los dos broches se cierran en V y muerden donde se juntan
			for s: float in [-1.0, 1.0]:
				_franja(e, a, base + lado * s * 1.7, (dir * reach - lado * s * 1.7).normalized(), reach, 0.8, 0.1, 0.5)
			C._area(e, a, base + dir * reach, 0.4, 0.9, {"radius": 0.95})

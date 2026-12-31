extends RefCounted
## Las cuarenta maniobras de las criaturas del Astillero Inverso: dos por especie, una de cerca y una grande, ninguna repetida.
## En data: "shape": &"aparejo", "fx": cuál. Las grandes son maniobras de barco: cabos que se tensan por babor y estribor,
## anclas, lastre, velas y escora. El cabo que se ve tendido antes de cada una dice por dónde va a pasar.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"declinacion": _declinacion(e, a, locked)
		&"andanada_ciega": _andanada_ciega(e, a, locked)
		&"fondeo": _fondeo(e, a, locked)
		&"naufragio": _naufragio(e, a, locked)
		&"brea": _brea(e, a, locked)
		&"latigo_cabo": _latigo_cabo(e, a, locked)
		&"carga_perdida": _carga_perdida(e, a, locked)
		&"quebranto": _quebranto(e, a, locked)
		&"racha": _racha(e, a, locked)
		&"senuelo": _senuelo(e, a, locked)
		&"nido": _nido(e, a, locked)
		&"vuelta_cadena": _vuelta_cadena(e, a, locked)
		&"bordadas": _bordadas(e, a, locked)
		&"marea_techo": _marea_techo(e, a, locked)
		&"sudestada": _sudestada(e, a, locked)
		&"aserrin": _aserrin(e, a, locked)
		&"comequilla": _comequilla(e, a, locked)
		&"virada": _virada(e, a, locked)
		&"soplo": _soplo(e, a, locked)
		&"horizonte": _horizonte(e, a, locked)
		_: _de_cerca(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var size := float(a.get("radius", 2.0))
	var dir := V._flat(to)
	var arco := float(a.get("arc", 100.0))
	match StringName(a.fx):
		&"declinacion": return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, 84.0, col, w)
		&"quebranto", &"soplo": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 5.6, col, w)
		&"racha": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 10.0, col, w)
		&"marea_techo": return Telegraph.spawn(e, &"line", e.global_position, dir, reach + 2.0, 8.4, col, w)
		&"bordadas": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 5.0, col, w)
		&"virada": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 6.4, col, w)
		&"comequilla": return Telegraph.spawn(e, &"line", e.global_position, dir, V._clamped(e, a, e.global_position + dir).distance_to(e.global_position), 2.0, col, w)
		&"andanada_ciega", &"naufragio", &"carga_perdida": size = 5.0
		&"senuelo", &"vuelta_cadena", &"sudestada", &"aserrin", &"horizonte": size = 4.2
		&"latigo_cabo", &"nido": size = 3.6
		&"brea", &"fondeo": size = 2.8
		&"duelo", &"leva": return Telegraph.spawn(e, &"circle", e.global_position, dir, reach, 0.0, col, w)
		&"espolon_real", &"casco_seco", &"dentellada", &"atropello": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 2.2, col, w)
		&"norte_falso", &"una_fondo", &"bisagra", &"costilla", &"tajamar", &"aleta_sal": return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, arco, col, w)
		&"remache", &"barrena", &"punta_este", &"sena", &"rizo", &"hilo_tenso", &"cierre": size = 2.0
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, e.global_position + dir), dir, size, 0.0, col, w)

## Punto de un círculo acostado alrededor de `at`; con `ang` 0 mira al norte.
static func _ronda(at: Vector3, ang: float, r: float) -> Vector3:
	return at + Vector3.FORWARD.rotated(Vector3.UP, ang) * r

## El ángulo con el que `_ronda` mira hacia `dir`.
static func _rumbo(dir: Vector3) -> float:
	return Vector3.FORWARD.signed_angle_to(dir, Vector3.UP)

## Un cabo tendido de `de` a `hasta`, que se ve durante `t` segundos: es el aviso de la maniobra, no lastima.
static func _cabo(e: Enemy, a: Dictionary, de: Vector3, hasta: Vector3, t: float, grueso := 0.03) -> void:
	for k in maxi(1, ceili(t / 0.25)):
		V._later(e, 0.25 * k, func() -> void: EnemyAttacks.beam_visual(e, de, hasta, StringName(a.element), grueso))

## Un proyectil de la especie, con los estados del golpe.
static func _tiro(e: Enemy, a: Dictionary, de: Vector3, dir: Vector3, vel: float, largo: float, mult: float, extra := {}) -> void:
	var p := {"statuses": e.attack_statuses(a), "radius": 0.3, "life": largo / vel}
	p.merge(extra, true)
	EnemyProjectile.fire(e, e.combatant, de, dir, vel, e.attack_damage(a) * mult, StringName(a.element), p)

## Aguja boreal: marca tres rumbos y los dos primeros están mal. Cada corrección achica el error a la mitad y pega más.
static func _declinacion(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.range)
	var mano := 1.0 if randf() < 0.5 else -1.0
	for n in 3:
		var error: float = [36.0, -18.0, 0.0][n]
		var d := dir.rotated(Vector3.UP, deg_to_rad(error * mano))
		V._later(e, 0.05 + 0.5 * n, func() -> void:
			_cabo(e, a, e.cast_point(), e.global_position + d * reach + Vector3.UP * 0.4, 0.4)
			for k in 7:
				C._area(e, a, e.global_position + d * reach * (k + 1) / 7.0, 0.4, 0.5 + 0.25 * n, {"radius": 0.8}))

## Almirante: dos barcos que no están abren fuego. Babor barre de proa a popa, estribor de popa a proa: hay que cambiar de borda.
static func _andanada_ciega(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	for b in 2:
		var s := -1.0 if b == 0 else 1.0
		for k in 5:
			var largo := (k - 2) * 1.9 * -s
			var cae := at + dir * largo + side * s * 1.15
			var t := 0.15 + 0.85 * b + 0.13 * k
			V._later(e, t, func() -> void:
				EnemyAttacks.beam_visual(e, cae + side * s * 9.0 + Vector3.UP * 4.0, cae, StringName(a.element), 0.05)
				C._area(e, a, cae, 0.45, 0.7, {"radius": 1.25, "knockback": 4.0}))

## Ancla hambrienta: fondea en el aire. El ancla cae donde estabas y después garrea hasta su boca, llevándose lo que enganche.
static func _fondeo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	_cabo(e, a, at + Vector3.UP * 9.0, at + Vector3.UP * 0.2, 0.7, 0.05)
	C._area(e, a, at, 0.7, 1.1, {"radius": 1.7})
	for s: float in [-1.0, 1.0]:
		C._area(e, a, at + C._lado(V._dir(e, locked)) * s * 1.7, 0.85, 0.5, {"radius": 0.8})
	V._later(e, 0.8, func() -> void: _cabo(e, a, at + Vector3.UP * 0.3, e.cast_point(), 0.9, 0.05))
	for k in 5:
		C._area(e, a, at.lerp(e.global_position, (k + 1) / 6.0), 1.0 + 0.14 * k, 0.4, {"radius": 1.15, "pull": 8.0})

## Boya fúnebre: el remolino de un barco que se va a pique. Se cierra de afuera para adentro y al final el centro devuelve todo.
static func _naufragio(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var giro := randf() * TAU
	for r in 3:
		var n := 11 - 3 * r
		for k in n:
			C._area(e, a, _ronda(at, giro + TAU * k / n + 0.5 * r, 5.0 - 1.5 * r), 0.4 + 0.42 * r + 0.03 * k, 0.4, {"radius": 1.05, "pull": 6.0})
	C._area(e, a, at, 1.9, 1.2, {"radius": 1.7, "knockback": 10.0})
	V._later(e, 1.65, func() -> void: _cabo(e, a, at, at + Vector3.UP * 8.0, 0.4, 0.08))

## Buzo seco: suelta el lastre. Las tres pesas caen una por una y de cada pozo sale una burbuja de brea que te sigue despacio.
static func _brea(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var base := _rumbo(V._dir(e, locked))
	for k in 3:
		var p := _ronda(at, base + TAU * k / 3.0, 1.9)
		C._area(e, a, p, 0.35 + 0.3 * k, 0.7, {"radius": 1.2, "linger": 1.8, "tick": 0.6})
		V._later(e, 0.55 + 0.3 * k, func() -> void:
			var d := V._flat(C._ahora(e, a, locked) - p).normalized()
			_tiro(e, a, p + Vector3.UP * 0.9, d if d != Vector3.ZERO else V._dir(e, locked), 4.2, 9.0, 0.5, {"radius": 0.5, "homing": 1.6, "splash": 1.3}))

## Cabrestante viudo: el cabo se corta en el amarre y barre media cubierta. Pegado al bolardo la punta no te alcanza.
static func _latigo_cabo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var mano := 1.0 if randf() < 0.5 else -1.0
	var amarre := at + C._lado(dir) * mano * 4.2
	_cabo(e, a, e.cast_point(), amarre + Vector3.UP * 0.8, 0.5, 0.05)
	for k in 7:
		var d := (-dir).rotated(Vector3.UP, mano * deg_to_rad(12.0 - 29.0 * k))
		V._later(e, 0.15 + 0.13 * k, func() -> void:
			EnemyAttacks.beam_visual(e, amarre + Vector3.UP * 0.8, amarre + d * 6.6 + Vector3.UP * 0.3, StringName(a.element), 0.05)
			for j in 4:
				C._area(e, a, amarre + d * (2.1 + 1.45 * j), 0.4, 0.45 + 0.12 * j, {"radius": 0.8, "knockback": 1.5 * j}))

## Cajón náufrago: la cubierta escora y la carga se corre por tres sendas; se endereza de golpe y vuelve por las que quedaron libres.
static func _carga_perdida(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var side := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	for n in 5:
		var vuelve := n % 2 == 1
		var s := 1.0 if vuelve else -1.0
		var de := at + dir * (n - 2) * 1.7 + side * s * 6.5 + Vector3.UP * 0.7
		var t := 1.15 if vuelve else 0.3
		V._later(e, t - 0.3, func() -> void: _cabo(e, a, de, de - side * s * 13.0, 0.3, 0.02))
		V._later(e, t, func() -> void: _tiro(e, a, de, -side * s, 11.0, 13.0, 0.75, {"radius": 0.55}))

## Carena de hueso: la quilla se arquea. Ceden primero las puntas, después lo de más adentro, y el quiebre va atravesado al medio.
static func _quebranto(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.range)
	for k in 9:
		var lejos := absi(k - 4)
		C._area(e, a, e.global_position + dir * (1.0 + (reach - 1.0) * k / 8.0), 0.35 + 0.22 * (4 - lejos), 0.6, {"radius": 0.95})
	for j in range(-3, 4):
		if j != 0:
			C._area(e, a, e.global_position + dir * (1.0 + (reach - 1.0) * 0.5) + C._lado(dir) * j * 1.25, 1.5 + 0.06 * absi(j), 0.9, {"radius": 0.95, "knockback": 6.0})

## Cometa de jarcia: tres rachas a todo lo ancho. Cada una deja un claro de calma, y el claro se corre un lugar.
static func _racha(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var claro := randi() % 5
	var corre := 1 if randf() < 0.5 else -1
	for f in 3:
		var libre := posmod(claro + corre * f, 5)
		V._later(e, 0.05 + 0.6 * f, func() -> void:
			for j in 5:
				if j != libre:
					var p := C._lado(dir) * (j - 2) * 2.0
					for i in 3: # la racha avanza: no pega en todo el largo a la vez
						C._area(e, a, e.global_position + p + dir * float(a.range) * (i + 0.7) / 3.2, 0.4 + 0.12 * i, 0.5, {"radius": 1.15, "knockback": 7.0}))

## Farol abismal: deja una luz que tira para adentro. Los dientes que la rodean se cierran en dos filas y la última es el mordisco.
static func _senuelo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var side := C._lado(V._dir(e, locked))
	_cabo(e, a, e.cast_point(), at + Vector3.UP * 1.2, 0.9, 0.02)
	C._area(e, a, at, 0.3, 0.1, {"radius": 3.4, "pull": 5.0})
	for fila in 2:
		for s: float in [-1.0, 1.0]:
			for k in 5:
				var d := side.rotated(Vector3.UP, deg_to_rad(-64.0 + 32.0 * k)) * s
				C._area(e, a, at + d * (3.6 - 1.4 * fila), 0.55 + 0.4 * fila + 0.05 * absi(k - 2), 0.5, {"radius": 0.75})
	C._area(e, a, at, 1.5, 1.1, {"radius": 1.35})

## Gaviota de clavos: teje el nido desde arriba, con una sola abertura. Lo que quede adentro recibe después todas las puntas juntas.
static func _nido(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var puerta := randf() * TAU
	for k in 9:
		var p := _ronda(at, puerta + TAU * (k + 1) / 10.0, 2.7)
		V._later(e, 0.05 * k, func() -> void: _tiro(e, a, p + Vector3.UP * 6.0, Vector3.DOWN, 16.0, 6.0, 0.3, {"radius": 0.3}))
		C._area(e, a, p, 0.4 + 0.05 * k, 0.35, {"radius": 0.7, "linger": 1.0, "tick": 0.5})
		V._later(e, 1.3, func() -> void: _tiro(e, a, p + Vector3.UP * 0.8, V._flat(at - p).normalized(), 13.0, 4.6, 0.4, {"radius": 0.25}))

## Grillete gemelo: los eslabones corren la ronda en sentidos contrarios. Donde se cruzan la cadena pega un tirón, dos veces.
static func _vuelta_cadena(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var base := _rumbo(-V._dir(e, locked))
	for k in range(1, 12):
		if k == 6:
			C._area(e, a, _ronda(at, base + PI, 3.0), 0.3 + 0.11 * k, 1.1, {"radius": 1.7, "pull": 7.0})
			continue
		for s: float in [-1.0, 1.0]:
			C._area(e, a, _ronda(at, base + s * TAU * k / 12.0, 3.0), 0.3 + 0.11 * k, 0.45, {"radius": 0.85})
	C._area(e, a, _ronda(at, base, 3.0), 1.65, 1.1, {"radius": 1.7, "pull": 7.0})
	V._later(e, 0.6, func() -> void: _cabo(e, a, _ronda(at, base + PI * 0.5, 3.0) + Vector3.UP * 0.5, _ronda(at, base - PI * 0.5, 3.0) + Vector3.UP * 0.5, 0.25, 0.05))

## Proa huérfana: navega de bolina. Tres bordadas en zigzag, y la estela queda abierta en el piso atrás de cada una.
static func _bordadas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.range)
	var mano := 1.0 if randf() < 0.5 else -1.0
	var vertices := [Vector2(0.0, 0.0), Vector2(0.34, mano * 2.4), Vector2(0.7, -mano * 2.4), Vector2(1.0, mano * 0.8)]
	for n in 3:
		var de: Vector2 = vertices[n]
		var a_: Vector2 = vertices[n + 1]
		for k in 5:
			var q := de.lerp(a_, (k + 1) / 5.0)
			C._area(e, a, e.global_position + dir * reach * q.x + C._lado(dir) * q.y, 0.3 + 0.45 * n + 0.06 * k, 0.6, {"radius": 1.0, "linger": 1.2, "tick": 0.6})

## Raya de bodega: la marea baja del techo. Primero se retira, fila por fila, y te arrastra; después vuelve toda de golpe.
static func _marea_techo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lejos := float(a.range) + 2.0
	for f in 5:
		for j in range(-2, 3):
			var ola := 0.35 * sin(j * 1.6)
			var p := e.global_position + dir * (lejos * (f + 0.8) / 5.0 + ola) + C._lado(dir) * j * 1.75
			C._area(e, a, p, 0.3 + 0.16 * (4 - f) + 0.03 * absi(j), 0.3, {"radius": 0.9, "pull": 5.0})
			if (f + j) % 2 == 0: # al volver ya no es pareja: rompe en damero
				C._area(e, a, p, 1.45 + 0.08 * f, 0.65, {"radius": 1.05, "knockback": 7.0})

## Rosa hendida: soplan los cinco vientos que le quedan, uno tras otro, hacia el blanco. Los tres que perdió son la salida.
static func _sudestada(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var orden := [3, 5, 0, 1, 2] # octavos desde el norte, con el sudeste primero; faltan sur, oeste y noroeste
	for n in 5:
		var de := _ronda(at, -TAU * float(orden[n]) / 8.0, 6.2)
		var d := V._flat(at - de).normalized()
		V._later(e, 0.24 * n, func() -> void: _cabo(e, a, de + Vector3.UP * 0.8, at + Vector3.UP * 0.8, 0.4, 0.02))
		V._later(e, 0.4 + 0.24 * n, func() -> void:
			for s in range(-1, 2):
				_tiro(e, a, de + C._lado(d) * s * 0.9 + Vector3.UP * 0.8, d, 13.0, 10.0, 0.4, {"radius": 0.32}))

## Sierra sorda: aserra el piso de lado a lado. Cada pasada cambia de mano y avanza un tablón; el aserrín queda flotando atrás.
static func _aserrin(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	for p in 4:
		var s := 1.0 if p % 2 == 0 else -1.0
		for k in 6:
			C._area(e, a, at + dir * (p - 1.8) * 1.3 + C._lado(dir) * s * (k - 2.5) * 1.35, 0.25 + 0.42 * p + 0.05 * k, 0.5, {"radius": 0.7})
		C._area(e, a, at + dir * (p - 2.4) * 1.3, 0.75 + 0.42 * p, 0.15, {"radius": 1.3, "linger": 1.4, "tick": 0.7})

## Teredo lunar: se mete en la madera y va por abajo. La galería avanza serpenteando y sale tres veces, siempre donde estés.
static func _comequilla(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	for k in 6:
		C._area(e, a, e.global_position.lerp(at, (k + 0.5) / 6.0) + C._lado(dir) * sin(k * 1.5) * 0.9, 0.2 + 0.09 * k, 0.3, {"radius": 0.6})
	for n in 3:
		V._later(e, 0.55 + 0.55 * n, func() -> void:
			C._area(e, a, C._ahora(e, a, locked), 0.55, 0.65 + 0.15 * n, {"radius": 1.15 + 0.2 * n, "knockback": 3.0}))

## Timón suelto: todo a la banda. La estela te pasa por un costado, dobla atrás tuyo y vuelve por el otro.
static func _virada(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var side := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	var largo := V._flat(at - e.global_position).length()
	var ruta: Array[Vector3] = []
	for k in 4:
		ruta.append(e.global_position + dir * largo * (k + 1) / 4.0 + side * 2.1)
	for k in range(1, 6):
		ruta.append(at + side * 2.1 * cos(PI * k / 6.0) + dir * 2.1 * sin(PI * k / 6.0))
	for k in 4:
		ruta.append(at - side * 2.1 - dir * largo * k / 4.0)
	for k in ruta.size():
		C._area(e, a, ruta[k], 0.3 + 0.09 * k, 0.65, {"radius": 1.0, "knockback": 5.0})
	C._area(e, a, at, 1.65, 0.6, {"radius": 1.2})

## Vela despierta: levanta dos paños a los costados y sopla por el callejón. Los paños queman al tocarlos; el soplo empuja hasta el fondo.
static func _soplo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.range)
	for s: float in [-1.0, 1.0]:
		var borde := C._lado(dir) * s * 2.4
		_cabo(e, a, e.global_position + borde + dir + Vector3.UP * 1.6, e.global_position + borde + dir * reach + Vector3.UP * 1.6, 0.8)
		for k in 6:
			C._area(e, a, e.global_position + borde + dir * reach * (k + 1) / 6.0, 0.3, 0.3, {"radius": 0.75, "linger": 1.7, "tick": 0.6})
	for k in 5:
		C._area(e, a, e.global_position + dir * reach * (k + 0.8) / 5.0, 0.95 + 0.1 * k, 0.8, {"radius": 1.5, "knockback": 9.0})

## Vigía inverso: da vuelta el horizonte. Media cubierta se hunde entera; cuando sube, se hunde la otra media.
static func _horizonte(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var linea := V._dir(e, locked).rotated(Vector3.UP, randf_range(-0.6, 0.6))
	var side := C._lado(linea) * (1.0 if randf() < 0.5 else -1.0)
	_cabo(e, a, at - linea * 5.0 + Vector3.UP * 0.5, at + linea * 5.0 + Vector3.UP * 0.5, 1.6, 0.05)
	for m in 2:
		var s := 1.0 if m == 0 else -1.0
		V._later(e, 0.05 + 0.85 * m, func() -> void:
			for q: Vector2 in [Vector2(-3.0, 1.2), Vector2(-1.0, 1.2), Vector2(1.0, 1.2), Vector2(3.0, 1.2), Vector2(-2.0, 3.1), Vector2(0.0, 3.1), Vector2(2.0, 3.1)]:
				C._area(e, a, at + linea * q.x + side * s * q.y, 0.7, 0.8, {"radius": 1.15}))


## Marca de un golpe de cerca: `f` metros hacia adelante, `s` al costado, a los `t` segundos, de radio `r`.
static func _marca(e: Enemy, a: Dictionary, dir: Vector3, f: float, s: float, t: float, r: float, mult := 0.6, extra := {}) -> void:
	var p := {"radius": r}
	p.merge(extra)
	C._area(e, a, e.global_position + dir * f + C._lado(dir) * s, t, mult, p)

## El golpe corto de cada especie. Sale del cuerpo y se dibuja con marcas en el suelo.
static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	var reach := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	var lejos := maxf(V._flat(at - e.global_position).length(), 1.2)
	var mano := 1.0 if randf() < 0.5 else -1.0
	match StringName(a.fx):
		&"norte_falso": # el norte pincha a un costado y enseguida el sur, que venía por atrás, barre el otro
			var falso := dir.rotated(Vector3.UP, mano * deg_to_rad(30.0))
			for k in 3:
				C._area(e, a, e.global_position + falso * reach * (k + 1) / 3.0, 0.1 + 0.04 * k, 0.4, {"radius": 0.5})
			for k in 3:
				C._area(e, a, e.global_position + dir.rotated(Vector3.UP, -mano * deg_to_rad(44.0 - 28.0 * k)) * reach * 0.75, 0.4 + 0.06 * k, 0.6, {"radius": 0.8})
		&"espolon_real": # amago cortito, estocada hasta el fondo y pomo para el que se metió adentro
			_marca(e, a, dir, reach * 0.4, 0.0, 0.08, 0.6, 0.2)
			for k in 5:
				_marca(e, a, dir, reach * (k + 1) / 5.0, 0.0, 0.32 + 0.02 * k, 0.45, 0.9)
			_marca(e, a, dir, 1.2, 0.0, 0.75, 0.9, 0.4, {"knockback": 8.0})
		&"una_fondo": # las dos uñas entran de los costados y se juntan donde está la boca
			for k in 3:
				for s: float in [-1.0, 1.0]:
					_marca(e, a, dir, reach * 0.65, s * (2.1 - 0.75 * k), 0.1 + 0.09 * k, 0.65, 0.35, {"pull": 4.0})
			_marca(e, a, dir, reach * 0.45, 0.0, 0.5, 0.9, 0.7)
		&"duelo": # dos campanadas: la primera suena pegada al bronce y la segunda, lejos
			C._area(e, a, e.global_position, 0.12, 0.5, {"radius": reach * 0.55, "knockback": 3.0})
			for k in 9:
				C._area(e, a, _ronda(e.global_position, TAU * k / 9.0, reach * 0.85), 0.6, 0.6, {"radius": 0.95})
		&"casco_seco": # cabezazo, y el agua del casco sale por el otro lado
			_marca(e, a, dir, lejos * 0.8, 0.0, 0.1, 1.2, 1.0, {"knockback": 7.0})
			for k in 3:
				C._area(e, a, e.global_position + dir.rotated(Vector3.UP, deg_to_rad(-22.0 + 22.0 * k)) * (lejos + 1.7), 0.45, 0.3, {"radius": 0.7, "linger": 0.9, "tick": 0.5})
		&"leva": # las seis barras giran un diente por vez: entre barra y barra se puede estar
			var desde := _rumbo(dir)
			for paso in 3:
				for k in 6:
					C._area(e, a, _ronda(e.global_position, desde + mano * TAU * (k + paso / 3.0) / 6.0, reach * 0.8), 0.1 + 0.28 * paso, 0.45, {"radius": 0.72, "knockback": 3.0})
		&"bisagra": # muerde con la tapa y escupe los clavos que se le aflojaron
			_marca(e, a, dir, reach * 0.4, 0.0, 0.08, 1.05, 0.9)
			V._later(e, 0.3, func() -> void:
				for k in 3:
					_tiro(e, a, e.global_position + Vector3.UP * 0.8, dir.rotated(Vector3.UP, deg_to_rad(-20.0 + 20.0 * k)), 12.0, reach + 1.5, 0.3, {"radius": 0.22}))
		&"costilla": # el costillar se cierra de a pares, de la punta hacia el pecho
			for k in 4:
				for s: float in [-1.0, 1.0]:
					C._area(e, a, e.global_position + dir.rotated(Vector3.UP, s * deg_to_rad(62.0 - 17.0 * k)) * reach * (0.9 - 0.08 * k), 0.1 + 0.12 * k, 0.45, {"radius": 0.8})
		&"hilo_tenso": # el hilo corta de borda a borda en un pestañeo y la cometa baja en picada atrás
			EnemyAttacks.beam_visual(e, at + side * 2.4 + Vector3.UP * 0.7, at - side * 2.4 + Vector3.UP * 0.7, StringName(a.element), 0.02)
			for k in 7:
				C._area(e, a, at + side * mano * (k - 3) * 0.75, 0.12 + 0.015 * k, 0.55, {"radius": 0.42})
			C._area(e, a, at, 0.5, 0.5, {"radius": 0.95})
		&"pestana": # la luz parpadea donde estás; el mordisco sale recién donde vas
			EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3.UP, StringName(a.element), 0.05)
			C._area(e, a, at, 0.1, 0.15, {"radius": 1.4})
			V._later(e, 0.2, func() -> void: C._area(e, a, C._ahora(e, a, locked), 0.3, 1.0, {"radius": 0.95}))
		&"remache": # cuatro picotazos en las esquinas del tablón y el martillazo al medio
			for k in 4:
				C._area(e, a, at + dir * (0.8 if k < 2 else -0.8) + side * mano * (0.8 if k in [0, 3] else -0.8), 0.06 + 0.1 * k, 0.28, {"radius": 0.5})
			C._area(e, a, at, 0.55, 0.7, {"radius": 0.7})
		&"cierre": # un gemelo cae adelante y el otro atrás, a la vez; lo del medio se cierra después
			for s: float in [-1.0, 1.0]:
				C._area(e, a, at + dir * s * 1.6, 0.15, 0.5, {"radius": 0.95, "pull": 5.0})
			C._area(e, a, at, 0.42, 0.7, {"radius": 0.8})
		&"tajamar": # parte el frente en dos y manda cada mitad para su banda
			for k in 4:
				for s: float in [-1.0, 1.0]:
					_marca(e, a, dir, reach * (0.95 - 0.13 * k), s * (0.35 + 0.65 * k), 0.08 + 0.08 * k, 0.75, 0.55, {"knockback": 6.0})
		&"aleta_sal": # un aletazo por banda; donde pega queda la sal
			for n in 2:
				var s := mano if n == 0 else -mano
				for k in 2:
					_marca(e, a, dir, reach * (0.45 + 0.4 * k), s * (0.9 + 0.3 * k), 0.1 + 0.3 * n + 0.05 * k, 0.9, 0.4, {"linger": 1.0, "tick": 0.5})
		&"punta_este": # siempre entra por el este, mire para donde mire
			for k in 4:
				C._area(e, a, at + Vector3.RIGHT * (1.8 - 1.0 * k), 0.12 + 0.06 * k, 0.5, {"radius": 0.7 - 0.08 * k})
		&"dentellada": # va mordiendo y vuelve mordiendo por el mismo tajo
			for k in 5:
				_marca(e, a, dir, reach * (k + 1) / 5.0, 0.0, 0.06 + 0.04 * k, 0.5, 0.35)
				_marca(e, a, dir, reach * (5 - k) / 5.0, 0.0, 0.42 + 0.04 * k, 0.5, 0.45, {"pull": 3.0})
		&"barrena": # la broca entra en espiral: afuera roza, en el centro agujerea
			for k in 9:
				C._area(e, a, _ronda(at, mano * TAU * k / 6.0, 1.7 - 0.19 * k), 0.08 + 0.055 * k, 0.2 + 0.04 * k, {"radius": 0.48})
			C._area(e, a, at, 0.68, 0.7, {"radius": 0.6})
		&"atropello": # te pasa por encima, derrapa para un costado y en la frenada se le vuela una cabilla
			for k in 3:
				_marca(e, a, dir, lejos * (k + 1) / 3.0, 0.0, 0.08 + 0.07 * k, 0.85, 0.5, {"knockback": 4.0})
			for k in 2:
				C._area(e, a, at + side * mano * 1.1 * (k + 1), 0.34 + 0.09 * k, 0.4, {"radius": 0.7})
			V._later(e, 0.5, func() -> void: _tiro(e, a, e.cast_point(), dir, 14.0, 6.0, 0.4))
		&"rizo": # la lona te rodea por los dos lados, se junta atrás y aprieta
			var frente := _rumbo(-dir)
			for k in 5:
				for s: float in [-1.0, 1.0]:
					if k in [0, 4] and s > 0.0:
						continue
					C._area(e, a, _ronda(at, frente + s * PI * k / 4.0, 1.7), 0.1 + 0.08 * k, 0.25, {"radius": 0.7})
			C._area(e, a, at, 0.62, 0.8, {"radius": 1.2, "pull": 4.0})
		&"sena": # tres señales: primero muestra las tres, en orden, y después las cumple
			var lugares := [at + side * 1.3, at - side * 1.3, at]
			lugares.shuffle()
			for k in 3:
				var p: Vector3 = lugares[k]
				V._later(e, 0.1 * k, func() -> void: EnemyAttacks.beam_visual(e, p + Vector3.UP * 3.0, p, StringName(a.element), 0.05))
				C._area(e, a, p, 0.4 + 0.24 * k, 0.6, {"radius": 0.95})

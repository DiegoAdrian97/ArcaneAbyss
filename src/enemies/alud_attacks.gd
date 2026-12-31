extends RefCounted
## Los cuarenta golpes de las criaturas de Villa Callada (Cumbres Eternas): dos por especie, uno de cerca y uno grande, ninguno repetido.
## En data: "shape": &"alud", "fx": cuál. Todo sale de áreas, proyectiles y rayos que ya se ven en coop.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"bolas": _bolas(e, a, locked)
		&"pista": _pista(e, a, locked)
		&"ocho": _ocho(e, a, locked)
		&"cornisa": _cornisa(e, a, locked)
		&"acecho": _acecho(e, a, locked)
		&"estampida": _estampida(e, a, locked)
		&"estrella": _estrella(e, a, locked)
		&"puas": _puas(e, a, locked)
		&"casa": _casa(e, a, locked)
		&"lazo": _lazo(e, a, locked)
		&"cuna": _cuna(e, a, locked)
		&"silencio": _silencio(e, a, locked)
		&"eco": _eco(e, a, locked)
		&"mandibula": _mandibula(e, a, locked)
		&"tiraje": _tiraje(e, a, locked)
		&"claro": _claro(e, a, locked)
		&"punto": _punto(e, a, locked)
		&"cristaliza": _cristaliza(e, a, locked)
		&"acumula": _acumula(e, a, locked)
		&"horas": _horas(e, a, locked)
		_: _de_cerca(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var size := float(a.get("radius", 2.0))
	var dir := V._flat(to)
	match StringName(a.fx):
		&"bolas": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 7.0, col, w)
		&"pista": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 5.0, col, w)
		&"estampida": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 9.4, col, w)
		&"cuna": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 3.0, col, w)
		&"cornisa": return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, 200.0, col, w)
		&"tiraje": return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, float(a.get("arc", 70.0)), col, w)
		&"puas": return Telegraph.spawn(e, &"circle", e.global_position, dir, reach, 0.0, col, w)
		&"ocho", &"estrella", &"punto", &"lazo", &"horas", &"cristaliza", &"claro": size = 4.4
		&"casa", &"mandibula", &"eco": size = 3.4
		&"derrape", &"rodada", &"luciernaga", &"cortina", &"resorte", &"pespunte", &"trepada":
			return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 2.4, col, w)
		&"garras", &"coces", &"bocado", &"mordiscos": size = 1.7
		&"faldon": return Telegraph.spawn(e, &"circle", e.global_position, dir, reach, 0.0, col, w)
		&"rastrillo", &"abrazo", &"cuernos", &"zarpa", &"latigo", &"bastones", &"portazo", &"palma":
			return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, float(a.get("arc", 100.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, e.global_position + dir), dir, size, 0.0, col, w)

## Punto de un círculo acostado alrededor de `at`.
static func _ronda(at: Vector3, ang: float, r: float) -> Vector3:
	return at + Vector3.FORWARD.rotated(Vector3.UP, ang) * r

## Muñeco: larga tres bolas por tres carriles. La chica llega volando y la grande, cuando ya te habías olvidado.
static func _bolas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var orden := [0, 1, 2]
	orden.shuffle()
	for i in 3:
		var n: int = orden[i]
		for k in 5:
			C._area(e, a, e.global_position + dir * float(a.get("range", 12.0)) * (k + 1) / 5.0 + C._lado(dir) * (i - 1) * 2.5,
				0.25 + k * (0.13 + 0.1 * n), 0.5 + 0.25 * n, {"radius": 0.8 + 0.3 * n, "knockback": 3.0 + 2.0 * n})

## Trineo: deja las dos huellas de los patines en una S que tarda en cerrarse. Por el medio se puede pasar.
static func _pista(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	for i in 8:
		var t := (i + 1) / 8.0
		var p := e.global_position + dir * float(a.get("range", 13.0)) * t + side * sin(t * TAU) * 1.8
		for s: float in [-1.15, 1.15]:
			C._area(e, a, p + side * s, 0.2 + 0.09 * i, 0.55, {"radius": 0.7, "linger": 1.8, "tick": 0.6})

## Abrigo: los guantes salen solos y dibujan un ocho acostado alrededor del blanco, uno persiguiendo al otro.
static func _ocho(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	for k in 9:
		var ang := TAU * (k + 0.5) / 9.0
		for s: float in [-1.0, 1.0]:
			C._area(e, a, at + C._lado(dir) * sin(ang) * s * 3.4 + dir * sin(ang * 2.0) * 1.8, 0.4 + 0.13 * k, 0.5, {"radius": 1.0})

## Cabra: la cornisa se quiebra en media luna desde las puntas hacia el medio, y lo último en caer es lo que tenés adelante.
static func _cornisa(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 7.0))
	for k in 4:
		for s: float in [-1.0, 1.0]:
			C._area(e, a, e.global_position + dir.rotated(Vector3.UP, s * deg_to_rad(92.0 - 25.0 * k)) * reach * 0.75, 0.3 + 0.2 * k, 0.6, {"radius": 1.4})
	C._area(e, a, e.global_position + dir * reach * 0.75, 1.2, 1.1, {"radius": 2.2, "knockback": 8.0})

## Búho: no ataca donde estás sino donde vas a estar. El que corre derecho, pierde.
static func _acecho(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var visto := {"at": C._ahora(e, a, locked)}
	for i in 4:
		V._later(e, 0.25 + 0.45 * i, func() -> void:
			var ahora := C._ahora(e, a, locked)
			var paso := V._flat(ahora - visto.at) / (0.25 if i == 0 else 0.45)
			visto.at = ahora
			var p := ahora + (paso * 0.55).limit_length(5.0)
			EnemyAttacks.beam_visual(e, e.cast_point(), p + Vector3.UP * 0.2, &"hielo", 0.03)
			C._area(e, a, p, 0.55, 0.75))

## Yak: la manada que ya no está pasa de largo por cinco carriles, en cualquier orden. Uno queda limpio.
static func _estampida(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var carriles := [-2, -1, 0, 1, 2]
	carriles.shuffle()
	for n in 4:
		for k in 5:
			C._area(e, a, e.global_position + dir * float(a.get("range", 12.0)) * (k + 0.8) / 5.0 + C._lado(dir) * float(carriles[n]) * 1.9,
				0.3 + 0.38 * n + 0.05 * k, 0.7, {"radius": 0.95, "knockback": 5.0})

## Liebre: salta de cueva en cueva dibujando una estrella alrededor del blanco y termina en el medio.
static func _estrella(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	for k in 5:
		V._later(e, 0.2 * k, func() -> void:
			var p := _ronda(at, turn + TAU * (k * 2 % 5) / 5.0, 3.5)
			EnemyAttacks.beam_visual(e, p + Vector3.UP * 0.4, _ronda(at, turn + TAU * ((k + 1) * 2 % 5) / 5.0, 3.5) + Vector3.UP * 0.4, &"hielo", 0.05)
			C._area(e, a, p, 0.45, 0.6, {"radius": 1.3}))
	C._area(e, a, at, 1.55, 1.1, {"radius": 1.9, "knockback": 6.0})

## Erizo: tira todas las púas en ronda y al rato las llama. Vuelven por donde fueron.
static func _puas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 9.0))
	var origin := e.cast_point()
	var va := func(from: Vector3, to: Vector3, mult: float) -> void:
		EnemyProjectile.fire(e, e.combatant, from, to - from, 12.0, e.attack_damage(a) * mult, &"hielo",
			{"statuses": e.attack_statuses(a), "radius": 0.3, "life": reach / 12.0})
	for i in 10:
		var lejos := origin + dir.rotated(Vector3.UP, TAU * i / 10.0) * reach
		va.call(origin, lejos, 0.6)
		V._later(e, reach / 12.0 + 0.5, func() -> void: va.call(lejos, origin, 0.8))

## Oso: levanta cuatro paredes de nieve alrededor del blanco, con una sola puerta. Después baja el techo.
static func _casa(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var puerta := randi() % 4
	for k in 4:
		var d := dir.rotated(Vector3.UP, PI * 0.5 * k)
		for i in 3:
			if k != puerta or i == 0:
				C._area(e, a, at + d * 3.0 + C._lado(d) * (i - 1.5) * 2.0, 0.45, 0.4, {"radius": 1.0, "linger": 1.7, "tick": 0.6})
	C._area(e, a, at, 2.0, 1.3, {"radius": 2.8, "knockback": 6.0})

## Soga: el lazo gira alrededor del blanco, lo sigue sin apuro y cada vuelta aprieta un poco más.
static func _lazo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var nudo := {"at": V._clamped(e, a, locked)}
	for k in 4:
		V._later(e, 0.5 * k, func() -> void:
			nudo.at += V._flat(C._ahora(e, a, locked) - nudo.at).limit_length(1.4)
			var r := 4.4 - 1.1 * k
			var n := 9 - 2 * k
			for i in n:
				C._area(e, a, _ronda(nudo.at, TAU * (i + 0.5 * k) / n, r), 0.5, 0.45, {"radius": 0.85})
			if k == 3:
				C._area(e, a, nudo.at, 0.75, 1.0, {"radius": 1.4, "pull": 7.0}))

## Esquiador: tres cuñas de nieve corren hacia adelante, cada una más abierta que la anterior.
static func _cuna(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	for w in 3:
		for j in range(-2, 3):
			var p := e.global_position + dir * (float(a.get("range", 12.0)) * (w + 1) / 3.0 - absf(j) * 0.9) + C._lado(dir) * j * (1.0 + 0.55 * w)
			C._area(e, a, p, 0.3 + 0.35 * w + 0.05 * absf(j), 0.7, {"radius": 0.95, "knockback": 5.0})

## Campana: toca tres veces sin hacer ruido. Entre toque y toque hay que quedarse quieto: solo cae sobre el que se mueve.
static func _silencio(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for i in 3:
		V._later(e, 1.0 * i, func() -> void:
			var antes := C._ahora(e, a, locked)
			Telegraph.spawn(e, &"circle", antes, Vector3.FORWARD, 1.0, 0.0, EnemyFx.color(&"arcano"), 0.7, true)
			V._later(e, 0.7, func() -> void:
				var ahora := C._ahora(e, a, locked)
				var paso := V._flat(ahora - antes)
				if paso.length() > 0.9:
					EnemyAttacks.beam_visual(e, ahora + Vector3.UP * 5.0, ahora, &"arcano", 0.12)
					C._area(e, a, ahora + paso.limit_length(1.6), 0.25, 0.9)))

## Marmota: el silbido pega en el cerro y vuelve torcido, cuatro veces, siempre pasando cerca del blanco.
static func _eco(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var rumbo := V._dir(e, locked)
	var desde := e.global_position
	for k in 4:
		var hasta := at + rumbo * 4.5
		for i in 4:
			C._area(e, a, desde.lerp(hasta, (i + 1) / 4.0), 0.3 + 0.42 * k, 0.45, {"radius": 0.8})
		var ida := desde
		V._later(e, 0.3 + 0.42 * k, func() -> void:
			EnemyAttacks.beam_visual(e, ida + Vector3.UP, hasta + Vector3.UP, &"arcano", 0.05))
		desde = hasta
		rumbo = -rumbo.rotated(Vector3.UP, deg_to_rad(38.0 if k % 2 == 0 else 62.0))

## Gusano: la boca sale de abajo y se cierra por adelante y por atrás. A los costados no hay dientes.
static func _mandibula(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			for i in 3:
				C._area(e, a, at + dir * s * (4.0 - 1.35 * k - absf(i - 1) * 0.6) + C._lado(dir) * (i - 1) * 1.5, 0.35 + 0.28 * k, 0.55, {"radius": 0.95})
	C._area(e, a, at, 1.25, 1.1, {"radius": 1.5})

## Estufa: abre la puerta y chupa el calor de todo lo que tiene adelante, de lejos a cerca. Después lo devuelve de golpe.
static func _tiraje(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 9.0))
	for w in 3:
		var n := 4 - w
		for i in n:
			var d := dir.rotated(Vector3.UP, deg_to_rad(float(a.get("arc", 70.0))) * ((i + 0.5) / n - 0.5))
			C._area(e, a, e.global_position + d * reach * (3 - w) / 3.6, 0.2 + 0.32 * w, 0.3, {"radius": 1.6, "pull": 7.0})
	C._area(e, a, e.global_position, 1.6, 1.2, {"radius": 4.0, "knockback": 9.0})

## Farol: se apaga todo menos un claro. Hay que llegar a la luz antes de que caiga el frío.
static func _claro(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var luz := _ronda(at, randf() * TAU, 3.4)
	for k in 5:
		V._later(e, 0.28 * k, func() -> void:
			EnemyAttacks.beam_visual(e, luz + Vector3.UP * 5.0, luz, &"fuego", 0.18))
	for i in 5:
		for j in 5:
			var p := at + Vector3(i - 2, 0, j - 2) * 2.4
			if V._flat(p - luz).length() > 2.7:
				C._area(e, a, p, 1.45, 1.0, {"radius": 1.5})

## Ovillo: teje el piso. Primero las pasadas de ida, después las cruzadas; entre punto y punto quedan los agujeros.
static func _punto(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	for k in 2:
		var largo := dir if k == 0 else side
		var ancho := side if k == 0 else dir
		for i in 3:
			var medio := at + ancho * (i - 1) * 3.0
			V._later(e, 0.15 + 0.7 * k + 0.12 * i, func() -> void:
				EnemyAttacks.beam_visual(e, medio - largo * 4.2 + Vector3.UP * 0.5, medio + largo * 4.2 + Vector3.UP * 0.5, &"fisico", 0.04)
				for q in 5:
					C._area(e, a, medio + largo * (q - 2) * 1.8, 0.45, 0.6, {"radius": 0.75}))

## Copo: cristaliza en el suelo. Seis brazos que crecen, y a mitad de camino a cada uno le salen dos ramas.
static func _cristaliza(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	C._area(e, a, at, 0.45, 0.8, {"radius": 1.0})
	for k in 6:
		var d := Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * k / 6.0)
		for i in 3:
			C._area(e, a, at + d * 1.6 * (i + 1), 0.6 + 0.2 * i, 0.55, {"radius": 0.7})
		for s: float in [-1.0, 1.0]:
			C._area(e, a, at + d * 3.2 + d.rotated(Vector3.UP, s * PI / 3.0) * 1.4, 1.1, 0.5, {"radius": 0.6})

## Ventisquero: manotea la nieve en cuatro montones que no se mueven, pero en cada pulso ocupan más.
static func _acumula(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	for i in 4:
		var p := _ronda(at, turn + TAU * i / 4.0, 3.0)
		for k in 3:
			C._area(e, a, p, 0.4 + 0.65 * k, 0.4 + 0.2 * k, {"radius": 0.9 + 0.7 * k})

## Cucú: dan las doce alrededor del blanco, hora por hora; con la última sale el pájaro y cae en el medio.
static func _horas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	for i in 12:
		C._area(e, a, _ronda(at, turn - TAU * i / 12.0, 4.2), 0.35 + 0.13 * i, 0.55, {"radius": 1.15})
	V._later(e, 1.75, func() -> void:
		EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3.UP * 0.4, &"fisico", 0.08)
		C._area(e, a, at, 0.4, 1.2, {"radius": 2.6, "knockback": 8.0}))


## Marca de un golpe de cerca: `f` metros hacia adelante, `s` al costado, a los `t` segundos, de radio `r`.
static func _marca(e: Enemy, a: Dictionary, dir: Vector3, f: float, s: float, t: float, r: float, mult := 0.6, extra := {}) -> void:
	var p := {"radius": r}
	p.merge(extra)
	C._area(e, a, e.global_position + dir * f + C._lado(dir) * s, t, mult, p)

## El golpe corto de cada especie. Se dibuja con marcas en el suelo delante de la criatura.
static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	var lejos := maxf(V._flat(at - e.global_position).length(), 1.2)
	var mano := 1.0 if randf() < 0.5 else -1.0
	match StringName(a.fx):
		&"rastrillo": # tres surcos de ramas que arrastran hacia el muñeco, de la punta para adentro
			for k in 3:
				for s: float in [-1.0, 0.0, 1.0]:
					_marca(e, a, dir, reach * (1.0 - 0.3 * k), s, 0.1 + 0.14 * k, 0.6, 0.4, {"pull": 3.0})
		&"derrape": # no va derecho: se abre y entra de costado
			for k in 6:
				var t := (k + 1) / 6.0
				_marca(e, a, dir, lejos * t, mano * sin(t * PI) * 2.6, 0.12 + 0.09 * k, 1.1, 0.55, {"knockback": 5.0})
		&"abrazo": # las dos mangas se cierran desde afuera y el pecho, vacío, queda para el final
			for k in 3:
				for s: float in [-1.0, 1.0]:
					_marca(e, a, dir, reach * 0.65, s * (2.4 - 0.9 * k), 0.1 + 0.16 * k, 0.75, 0.4)
			_marca(e, a, dir, reach * 0.65, 0.0, 0.62, 1.0, 0.7, {"pull": 5.0})
		&"trepada": # tres pisadas cada vez más pesadas, como si subiera, y el topetazo arriba
			for k in 4:
				_marca(e, a, dir, lejos * (k + 1) / 4.0, 0.3 * mano * (1 if k % 2 == 0 else -1), 0.1 + 0.17 * k, 0.6 + 0.25 * k, 0.25 + 0.2 * k, {"knockback": 2.0 * k})
		&"garras": # primero el talón sobre la presa, después los cuatro dedos alrededor
			C._area(e, a, at, 0.12, 0.7, {"radius": 1.0})
			for k in 4:
				C._area(e, a, at + dir.rotated(Vector3.UP, PI * 0.25 + PI * 0.5 * k) * 1.5, 0.4, 0.5, {"radius": 0.65})
		&"cuernos": # dos cuernos en paralelo; el que se mete en el medio se come el cabezazo que levanta
			for k in 3:
				for s: float in [-1.15, 1.15]:
					_marca(e, a, dir, reach * (k + 1) / 3.0, s, 0.1 + 0.08 * k, 0.7, 0.55)
			_marca(e, a, dir, reach * 0.6, 0.0, 0.55, 1.1, 0.9, {"knockback": 9.0})
		&"coces": # dos patadas al mismo lugar: la segunda es la que se cobra
			C._area(e, a, at, 0.1, 0.4, {"radius": 0.8})
			C._area(e, a, at, 0.42, 0.8, {"radius": 1.5, "knockback": 7.0})
		&"rodada": # pasa rodando por un carril y vuelve por el de al lado
			for k in 5:
				_marca(e, a, dir, reach * (k + 1) / 5.0, 0.0, 0.1 + 0.07 * k, 0.9, 0.5)
				_marca(e, a, dir, reach * (5 - k) / 5.0, mano * 1.9, 0.65 + 0.07 * k, 0.9, 0.5)
		&"zarpa": # cuatro uñas en diagonal, de un hombro a la cadera contraria
			for k in 4:
				for i in 3:
					_marca(e, a, dir, reach * 0.95 - i * 0.95 - k * 0.2, mano * (-1.7 + i * 1.3 + k * 0.45), 0.1 + 0.11 * i, 0.55, 0.45, {"knockback": 3.0})
		&"latigo": # cerca apenas roza; la punta corta el aire
			for k in 4:
				_marca(e, a, dir, reach * (k + 1) / 4.0, mano * sin(k * 1.3) * 0.5, 0.1 + 0.06 * k, 0.55, 0.2)
			_marca(e, a, dir, reach, 0.0, 0.42, 0.9, 1.3)
		&"bastones": # izquierda, derecha, izquierda, derecha: cada clavada un paso más allá
			for k in 4:
				_marca(e, a, dir, reach * (0.35 + 0.22 * k), mano * (0.6 if k % 2 == 0 else -0.6), 0.1 + 0.15 * k, 0.75, 0.5)
		&"faldon": # el borde de bronce barre en redondo; pegado al cuerpo no llega
			for k in 10:
				C._area(e, a, e.global_position + dir.rotated(Vector3.UP, mano * TAU * k / 10.0) * reach * 0.8, 0.1 + 0.05 * k, 0.8, {"radius": 0.8, "knockback": 6.0})
		&"mordiscos": # tres mordiscos chicos, cada uno donde estés en ese momento
			for k in 3:
				V._later(e, 0.24 * k, func() -> void: C._area(e, a, C._ahora(e, a, locked), 0.22, 0.45, {"radius": 0.7}))
		&"bocado": # el piso se hunde, chupa hacia adentro y escupe
			C._area(e, a, at, 0.15, 0.3, {"radius": 1.9, "pull": 6.0})
			C._area(e, a, at, 0.6, 1.0, {"radius": 1.2, "knockback": 8.0})
		&"portazo": # la puerta gira desde una bisagra: del lado de afuera llega más tarde y más fuerte
			for k in 4:
				for i in 3:
					var d := dir.rotated(Vector3.UP, mano * (deg_to_rad(75.0) - deg_to_rad(42.0) * k))
					C._area(e, a, e.global_position + d * reach * (i + 1) / 3.0, 0.1 + 0.09 * k, 0.35 + 0.15 * i, {"radius": 0.65, "knockback": 2.0 * k})
		&"luciernaga": # una chispa que se acerca a los saltos, dudando, y se queda encendida donde cae
			for k in 5:
				_marca(e, a, dir, lejos * (k + 1) / 5.0, mano * (1.6 - 0.4 * k) * (1 if k % 2 == 0 else -1), 0.1 + 0.15 * k, 0.65, 0.4)
			C._area(e, a, at, 0.95, 0.5, {"radius": 1.1, "linger": 1.6, "tick": 0.5})
		&"pespunte": # puntada larga de ida; al volver, la aguja sale por los huecos que había dejado
			for k in 6:
				_marca(e, a, dir, reach * (k + 1) / 6.0, 0.0, 0.1 + 0.05 * k if k % 2 == 0 else 0.85 - 0.05 * k, 0.6, 0.6)
		&"cortina": # cinco esquirlas en fila, todas derechas; la del medio espera a que te metas
			for k in range(-2, 3):
				V._later(e, 0.55 if k == 0 else 0.05, func() -> void:
					EnemyProjectile.fire(e, e.combatant, e.cast_point() + C._lado(dir) * k * 0.9, dir, 15.0, e.attack_damage(a) * 0.6, &"hielo",
						{"statuses": e.attack_statuses(a), "radius": 0.28, "life": reach / 15.0}))
		&"palma": # queda la mano marcada en la nieve; después los dedos se cierran sobre la palma
			_marca(e, a, dir, reach * 0.5, 0.0, 0.15, 1.1, 0.6)
			for k in 5:
				var d := dir.rotated(Vector3.UP, deg_to_rad(-60.0 + 30.0 * k))
				for i in 2:
					C._area(e, a, e.global_position + dir * reach * 0.5 + d * (1.7 - 0.8 * i), 0.15 + 0.4 * i, 0.4, {"radius": 0.5})
		&"resorte": # tres picotazos, cada uno más lejos: el resorte se va aflojando
			for k in 3:
				V._later(e, 0.3 * k, func() -> void:
					var p := e.global_position + dir * lejos * (k + 1) / 3.0 if k < 2 else C._ahora(e, a, locked)
					EnemyAttacks.beam_visual(e, e.cast_point(), p + Vector3.UP * 0.4, &"fisico", 0.05)
					C._area(e, a, p, 0.22, 0.4 + 0.2 * k, {"radius": 0.8 + 0.2 * k}))

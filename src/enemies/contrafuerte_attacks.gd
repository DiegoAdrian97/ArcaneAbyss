extends RefCounted
## Los cuarenta golpes de las criaturas del Contrafuerte (Cumbres Eternas): dos por especie, uno de cerca y uno grande, ninguno
## repetido. En data: "shape": &"contrafuerte", "fx": cuál. Todo sale de áreas, proyectiles y rayos que ya se ven en coop.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"pliegues": _pliegues(e, a, locked)
		&"rosca": _rosca(e, a, locked)
		&"arcada": _arcada(e, a, locked)
		&"gotera": _gotera(e, a, locked)
		&"voluta": _voluta(e, a, locked)
		&"desbarranque": _desbarranque(e, a, locked)
		&"pendulo": _pendulo(e, a, locked)
		&"andanada": _andanada(e, a, locked)
		&"redoble": _redoble(e, a, locked)
		&"flanqueo": _flanqueo(e, a, locked)
		&"espina": _espina(e, a, locked)
		&"imaginaria": _imaginaria(e, a, locked)
		&"amanecer": _amanecer(e, a, locked)
		&"borbotones": _borbotones(e, a, locked)
		&"contraempuje": _contraempuje(e, a, locked)
		&"marcha": _marcha(e, a, locked)
		&"escalera": _escalera(e, a, locked)
		&"metralla": _metralla(e, a, locked)
		&"pano": _pano(e, a, locked)
		&"sonar": _sonar(e, a, locked)
		_: _de_cerca(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var size := float(a.get("radius", 2.0))
	var dir := V._flat(to)
	match StringName(a.fx):
		&"pliegues": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 8.4, col, w)
		&"rosca", &"escalera": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 4.6, col, w)
		&"arcada", &"contraempuje": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 5.6, col, w)
		&"andanada": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 7.0, col, w)
		&"desbarranque": return Telegraph.spawn(e, &"line", e.global_position, dir, reach + 3.0, 6.4, col, w)
		&"espina", &"marcha": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 2.4, col, w)
		&"amanecer": return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, 140.0, col, w)
		&"redoble", &"voluta", &"sonar": return Telegraph.spawn(e, &"circle", e.global_position, dir, reach * 0.75, 0.0, col, w)
		&"flanqueo", &"imaginaria", &"pano", &"borbotones": size = 4.2
		&"hombrazo", &"topada", &"gancho", &"baba", &"picada", &"bolita", &"encima":
			return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 2.4, col, w)
		&"equis", &"tripode", &"zapateo", &"palillos", &"cucharon": size = 1.8
		&"ladeo", &"tapa", &"sablazo", &"lanzazos", &"llavero", &"tablon", &"espolones":
			return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, float(a.get("arc", 100.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, e.global_position + dir), dir, size, 0.0, col, w)

## Punto de un círculo acostado alrededor de `at`.
static func _ronda(at: Vector3, ang: float, r: float) -> Vector3:
	return at + Vector3.FORWARD.rotated(Vector3.UP, ang) * r

## Hombro de cantera: empuja el piso y el piso se pliega como una alfombra. Suben las lomas; cuando bajan, suben los valles.
static func _pliegues(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 11.0))
	for k in 6:
		var t := 0.35 + 0.05 * k if k % 2 == 0 else 1.25 + 0.05 * k
		for j in range(-2, 3):
			C._area(e, a, e.global_position + dir * reach * (k + 0.7) / 6.0 + C._lado(dir) * j * 1.8, t, 0.65, {"radius": 0.95, "knockback": 4.0})

## Gato mecánico: dos filos de rosca avanzan enroscados. Entre cruce y cruce queda un ojo donde cabe uno justo.
static func _rosca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 10.0))
	for k in 10:
		var t := (k + 1) / 10.0
		var vuelta := cos(t * TAU * 1.25) * 2.0
		for s: float in [-1.0, 1.0]:
			C._area(e, a, e.global_position + dir * reach * t + C._lado(dir) * vuelta * s, 0.3 + 0.11 * k, 0.5, {"radius": 0.75})

## Arco andante: levanta una galería tramo a tramo. Caen los pilares de los costados y al rato, por el medio, la clave.
static func _arcada(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 11.0))
	for k in 4:
		var p := e.global_position + dir * reach * (k + 0.8) / 4.0
		for s: float in [-1.0, 1.0]:
			C._area(e, a, p + C._lado(dir) * s * 2.3, 0.3 + 0.28 * k, 0.6, {"radius": 1.1})
			EnemyAttacks.beam_visual(e, p + C._lado(dir) * s * 2.3, p + Vector3.UP * 3.2, &"fisico", 0.05)
		C._area(e, a, p, 0.95 + 0.28 * k, 0.95, {"radius": 1.35, "knockback": 5.0})

## Gárgola: una gota sola, siempre en el mismo lugar. Lo que pega es la onda, y cada onda llega más lejos que la anterior.
static func _gotera(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	for k in 3:
		var r := 1.6 + 1.5 * k
		var n := 6 + 3 * k
		C._area(e, a, at, 0.35 + 0.6 * k, 0.4, {"radius": 0.7})
		V._later(e, 0.1 + 0.6 * k, func() -> void: EnemyAttacks.beam_visual(e, at + Vector3.UP * 6.0, at, &"hielo", 0.06))
		for i in n:
			C._area(e, a, _ronda(at, TAU * i / n, r), 0.6 + 0.6 * k, 0.55, {"radius": 0.85})

## Caracol de garita: la baba sale del pie y dibuja la concha en el piso, de adentro para afuera. Por el surco se puede salir.
static func _voluta(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var reach := float(a.get("range", 8.0))
	var base := e.global_position
	var desde := Vector3.FORWARD.signed_angle_to(V._dir(e, locked), Vector3.UP)
	for k in 18:
		var t := (k + 1) / 18.0
		C._area(e, a, _ronda(base, desde + TAU * 2.0 * t, 1.6 + (reach - 1.6) * t), 0.25 + 0.08 * k, 0.45, {"radius": 0.75, "linger": 1.6, "tick": 0.6})

## Mula: las piedras que tiró antes vuelven rodando desde atrás del blanco hacia ella, cada una por su senda.
static func _desbarranque(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lejos := float(a.get("range", 11.0)) + 3.0
	var sendas := [-1.0, 0.0, 1.0]
	sendas.shuffle()
	for n in 3:
		var s: float = sendas[n]
		for k in 6:
			C._area(e, a, e.global_position + dir * lejos * (6 - k) / 6.0 + C._lado(dir) * s * (2.6 - 0.3 * k), 0.4 + 0.34 * n + 0.1 * k, 0.6, {"radius": 0.9, "pull": 4.0})

## Plomada: el plomo va y viene sobre el blanco. Cada ida es más corta, y donde se para cae a pique.
static func _pendulo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var side := C._lado(V._dir(e, locked))
	for v in 4:
		var amp := 4.6 - 1.2 * v
		var va := 1.0 if v % 2 == 0 else -1.0
		for k in 5:
			var p := at + side * va * amp * (k - 2) / 2.0
			C._area(e, a, p, 0.3 + 0.55 * v + 0.07 * k, 0.45, {"radius": 0.8})
		V._later(e, 0.3 + 0.55 * v, func() -> void: EnemyAttacks.beam_visual(e, at + Vector3.UP * 6.0, at + side * va * amp + Vector3.UP * 0.3, &"arcano", 0.04))
	C._area(e, a, at, 2.75, 1.3, {"radius": 1.5, "knockback": 7.0})

## Ballesta zancuda: tres filas de virotes. Cada fila tapa los huecos de la anterior, así que hay que correrse medio paso por vez.
static func _andanada(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 14.0))
	for f in 3:
		V._later(e, 0.05 + 0.6 * f, func() -> void:
			for j in 4:
				EnemyProjectile.fire(e, e.combatant, e.cast_point() + C._lado(dir) * ((j - 1.5) * 1.9 + (0.95 if f == 1 else 0.0)), dir, 17.0, e.attack_damage(a) * 0.65, &"fisico",
					{"statuses": e.attack_statuses(a), "radius": 0.3, "life": reach / 17.0}))

## Tambor: tan, tan, y los dos juntos. El que aprende el compás se queda en el medio y después cruza.
static func _redoble(e: Enemy, a: Dictionary, _locked: Vector3) -> void:
	var base := e.global_position
	var compas := [[0.35, 2.4], [0.75, 5.4], [1.5, 2.4], [1.5, 5.4]]
	for q: Array in compas:
		var r: float = q[1]
		var n := 7 if r < 4.0 else 14
		for i in n:
			C._area(e, a, _ronda(base, TAU * i / n, r), q[0], 0.5, {"radius": 1.15, "knockback": 3.0})

## Mariscal: marca tres frentes de cuatro y ataca los tres. El cuarto lo guarda para el que se escapó por ahí.
static func _flanqueo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var guardado := randi() % 4
	for k in 4:
		var d := dir.rotated(Vector3.UP, PI * 0.5 * k)
		var t := 1.7 if k == guardado else 0.7
		for q: Vector2 in [Vector2(1.9, -0.95), Vector2(1.9, 0.95), Vector2(3.8, -1.9), Vector2(3.8, 0.0), Vector2(3.8, 1.9)]:
			V._later(e, t - 0.6, func() -> void:
				C._area(e, a, at + d * q.x + C._lado(d) * q.y, 0.6, 1.0 if k == guardado else 0.65, {"radius": 1.05}))

## Ariete: embiste el suelo y la rajadura le sale como un espinazo, con las costillas abriéndose de a pares.
static func _espina(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 11.0))
	for k in 6:
		var p := e.global_position + dir * reach * (k + 1) / 6.0
		C._area(e, a, p, 0.25 + 0.1 * k, 0.7, {"radius": 0.85, "knockback": 5.0})
		if k % 2 == 1:
			for s: float in [-1.0, 1.0]:
				for i in 2:
					C._area(e, a, p + (C._lado(dir) * s - dir * 0.45) * (1.5 + 1.4 * i), 0.5 + 0.1 * k + 0.16 * i, 0.45, {"radius": 0.7})

## Centinela sin relevo: dos rondines caminan la cuadra alrededor del blanco, cada uno pisándole los talones al otro.
static func _imaginaria(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	var esquinas := [dir + side, dir - side, -dir - side, -dir + side]
	for k in 12:
		for r in 2:
			var paso := (k + r * 6) % 12
			var de: Vector3 = esquinas[floori(paso / 3.0)]
			var a_: Vector3 = esquinas[(floori(paso / 3.0) + 1) % 4]
			C._area(e, a, at + de.lerp(a_, (paso % 3) / 3.0) * 2.9, 0.3 + 0.15 * k, 0.5, {"radius": 0.95})
	C._area(e, a, at, 2.3, 0.9, {"radius": 1.3})

## Gallo de diana: amanece. El sol sale por el medio y los rayos se van abriendo de a pares hasta el horizonte.
static func _amanecer(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 10.0))
	for k in 4:
		for s: float in [-1.0, 1.0]:
			if k == 0 and s > 0.0:
				continue
			var d := dir.rotated(Vector3.UP, deg_to_rad(22.0) * k * s)
			V._later(e, 0.3 * k, func() -> void:
				EnemyAttacks.beam_visual(e, e.cast_point(), e.global_position + d * reach + Vector3.UP * 0.6, &"fuego", 0.06)
				for i in 4:
					C._area(e, a, e.global_position + d * reach * (i + 1) / 4.0, 0.4, 0.6, {"radius": 0.7 + 0.15 * i}))

## Marmita: siete burbujas a la vista, de la más chica a la más gorda. Revientan en ese orden y la gorda está abajo tuyo.
static func _borbotones(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	for k in 7:
		var p := at if k == 6 else _ronda(at, turn + TAU * (k * 5 % 6) / 6.0, 3.4)
		C._area(e, a, p, 0.45 + 0.24 * k, 0.35 + 0.1 * k, {"radius": 0.7 + 0.24 * k, "linger": 1.2 if k < 6 else 0.0, "tick": 0.6})

## El que empuja de adentro: un frente viene desde él y otro desde el lado de allá. Se encuentran en el medio y no cede ninguno.
static func _contraempuje(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			for j in range(-1, 2):
				C._area(e, a, at + dir * s * (4.8 - 1.7 * k) + C._lado(dir) * j * 1.8, 0.35 + 0.35 * k + (0.16 if s > 0.0 else 0.0), 0.5, {"radius": 1.0})
	for j in range(-3, 4): # la grieta de la presión, cruzada
		C._area(e, a, at + C._lado(dir) * j * 1.4, 1.65 + 0.05 * absf(j), 0.9, {"radius": 0.85, "knockback": 6.0})

## Botas huérfanas: marcha en el lugar, marcha de frente, y a la voz de nadie giran hacia donde te fuiste.
static func _marcha(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var tramo := maxf(V._flat(V._clamped(e, a, locked) - e.global_position).length(), 3.0)
	var esquina := e.global_position + dir * tramo
	var pisa := func(desde: Vector3, d: Vector3, largo: float) -> void:
		for k in 5:
			C._area(e, a, desde + d * largo * (k + 1) / 5.0 + C._lado(d) * (0.55 if k % 2 == 0 else -0.55), 0.25 + 0.14 * k, 0.55, {"radius": 0.75})
	pisa.call(e.global_position, dir, tramo)
	V._later(e, 0.95, func() -> void:
		var d := V._flat(C._ahora(e, a, locked) - esquina)
		pisa.call(esquina, dir if d.length() < 0.5 else d.normalized(), 5.5))

## Andamio: tira una escalera al piso. Primero los dos largueros, y después los peldaños, uno por uno, hacia vos.
static func _escalera(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 11.0))
	for k in 7:
		for s: float in [-1.0, 1.0]:
			C._area(e, a, e.global_position + dir * reach * (k + 1) / 7.0 + C._lado(dir) * s * 1.9, 0.35, 0.6, {"radius": 0.8})
	for k in 5:
		for j: float in [-0.7, 0.7]:
			C._area(e, a, e.global_position + dir * reach * (k + 1) / 5.0 + C._lado(dir) * j, 0.8 + 0.2 * k, 0.6, {"radius": 0.75})

## Quirquincho: un tiro por elevación. La bala abre un pozo donde estabas y los cascos salen en cruz de ahí.
static func _metralla(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	EnemyAttacks.beam_visual(e, e.cast_point(), e.cast_point().lerp(at, 0.4) + Vector3.UP * 7.0, &"fuego", 0.08)
	V._later(e, 0.45, func() -> void: EnemyAttacks.beam_visual(e, at + Vector3.UP * 8.0, at, &"fuego", 0.1))
	C._area(e, a, at, 0.8, 1.1, {"radius": 2.2, "knockback": 7.0})
	V._later(e, 0.85, func() -> void:
		for i in 6:
			EnemyProjectile.fire(e, e.combatant, _ronda(at, turn + TAU * i / 6.0, 0.6) + Vector3.UP * 0.8, Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / 6.0), 10.0,
				e.attack_damage(a) * 0.45, &"fuego", {"statuses": e.attack_statuses(a), "radius": 0.3, "life": 0.7}))

## Estandarte: el paño cae sobre el blanco por una punta y se va tendiendo en diagonal hasta la contraria.
static func _pano(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var mano := 1.0 if randf() < 0.5 else -1.0
	for i in 4:
		for j in 4:
			C._area(e, a, at + dir * (i - 1.5) * 2.1 + C._lado(dir) * mano * (j - 1.5) * 2.1, 0.3 + 0.22 * (i + j), 0.6, {"radius": 1.1})

## Murciélago de cerrojo: grita, y donde el grito lo encuentra, te encuentra. Cada grito tarda menos en volver.
static func _sonar(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var espera := [0.95, 0.65, 0.4]
	var t := 0.0
	for k in 3:
		var tarda: float = espera[k]
		V._later(e, t, func() -> void:
			var at := C._ahora(e, a, locked)
			EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3.UP, &"oscuridad", 0.04)
			C._area(e, a, at, tarda, 0.6 + 0.15 * k, {"radius": 1.9 - 0.3 * k}))
		t += tarda


## Marca de un golpe de cerca: `f` metros hacia adelante, `s` al costado, a los `t` segundos, de radio `r`.
static func _marca(e: Enemy, a: Dictionary, dir: Vector3, f: float, s: float, t: float, r: float, mult := 0.6, extra := {}) -> void:
	var p := {"radius": r}
	p.merge(extra)
	C._area(e, a, e.global_position + dir * f + C._lado(dir) * s, t, mult, p)

## El golpe corto de cada especie. Se dibuja con marcas en el suelo delante de la criatura.
static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	var reach := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	var lejos := maxf(V._flat(at - e.global_position).length(), 1.2)
	var mano := 1.0 if randf() < 0.5 else -1.0
	match StringName(a.fx):
		&"hombrazo": # un solo golpe que ocupa todo el frente, y el polvo que sale por los costados
			_marca(e, a, dir, reach * 0.6, 0.0, 0.12, 1.5, 1.0, {"knockback": 10.0})
			for s: float in [-1.0, 1.0]:
				_marca(e, a, dir, reach * 0.45, s * 2.2, 0.45, 0.7, 0.3)
		&"equis": # dos zarpazos cruzados que se tocan en el medio
			for k in 3:
				_marca(e, a, dir, lejos - 0.8 + 0.8 * k, (k - 1) * 0.9, 0.1 + 0.05 * k, 0.55, 0.45)
				_marca(e, a, dir, lejos - 0.8 + 0.8 * k, (1 - k) * 0.9, 0.42 + 0.05 * k, 0.55, 0.45)
		&"encima": # te pasa por arriba: el primer pie cae detrás tuyo y el segundo, donde estabas
			_marca(e, a, dir, lejos + 1.6, mano * 0.5, 0.12, 1.1, 0.7, {"pull": 4.0})
			_marca(e, a, dir, lejos, -mano * 0.5, 0.45, 1.2, 0.9)
		&"picada": # baja derecho, rebota en la piedra y sale en V para un costado
			for k in 3:
				_marca(e, a, dir, lejos * (k + 1) / 3.0, 0.0, 0.1 + 0.06 * k, 0.75, 0.5)
			for k in 2:
				C._area(e, a, at + (side * mano - dir * 0.6).normalized() * 1.5 * (k + 1), 0.36 + 0.1 * k, 0.45, {"radius": 0.75})
		&"baba": # tres manchas que no lastiman de golpe: lastiman por quedarse
			for k in 3:
				_marca(e, a, dir, reach * (k + 1) / 3.0, mano * 0.4 * (k - 1), 0.12 + 0.16 * k, 0.9, 0.3, {"linger": 2.4, "tick": 0.5})
		&"ladeo": # se inclina y la carga se le vuelca entera de un lado; del otro no pasa nada
			for k in 4:
				C._area(e, a, e.global_position + dir.rotated(Vector3.UP, -mano * deg_to_rad(12.0 + 30.0 * k)) * reach * 0.7, 0.12 + 0.05 * k, 0.6, {"radius": 0.95, "knockback": 4.0})
		&"aplomo": # el plomo cae a pique: chiquito y con todo el peso adentro
			C._area(e, a, at, 0.4, 1.6, {"radius": 0.75, "knockback": 2.0})
		&"tripode": # las tres patas se clavan alrededor de tu pie y después la culata en el medio
			for k in 3:
				C._area(e, a, _ronda(at, Vector3.FORWARD.signed_angle_to(dir, Vector3.UP) + TAU * k / 3.0, 1.3), 0.1 + 0.12 * k, 0.45, {"radius": 0.6})
			C._area(e, a, at, 0.58, 0.8, {"radius": 0.8})
		&"palillos": # derecha, izquierda, derecha, izquierda, cada vez más rápido
			var t := 0.1
			for k in 6:
				_marca(e, a, dir, lejos, 0.65 if k % 2 == 0 else -0.65, t, 0.65, 0.3)
				t += 0.2 - 0.025 * k
		&"sablazo": # corta solo con la punta, de hombro a hombro; pegado al pedestal no llega
			for k in 6:
				C._area(e, a, e.global_position + dir.rotated(Vector3.UP, mano * deg_to_rad(65.0 - 26.0 * k)) * reach * 0.9, 0.1 + 0.05 * k, 0.75, {"radius": 0.75, "knockback": 3.0})
		&"topada": # pega derecho y la onda sale para los dos costados, en T
			for k in 2:
				_marca(e, a, dir, reach * (k + 1) / 2.0, 0.0, 0.1 + 0.08 * k, 0.85, 0.7, {"knockback": 8.0})
			for k in 2:
				for s: float in [-1.0, 1.0]:
					_marca(e, a, dir, reach, s * 1.4 * (k + 1), 0.32 + 0.1 * k, 0.65, 0.35)
		&"gancho": # la pica va hasta el fondo y al volver el garfio trae lo que encuentra
			for k in 4:
				_marca(e, a, dir, reach * (k + 1) / 4.0, 0.0, 0.08 + 0.04 * k, 0.5, 0.35)
			_marca(e, a, dir, reach, 0.0, 0.45, 0.9, 0.5, {"pull": 9.0})
			_marca(e, a, dir, reach * 0.4, 0.0, 0.75, 1.0, 0.7)
		&"espolones": # un espolón, el otro, y el aletazo que lo saca de ahí
			_marca(e, a, dir, reach * 0.55, -0.4 * mano, 0.1, 0.65, 0.5)
			_marca(e, a, dir, reach * 0.85, 0.4 * mano, 0.26, 0.65, 0.5)
			C._area(e, a, e.global_position, 0.6, 0.25, {"radius": 2.0, "knockback": 9.0})
		&"cucharon": # te sirve: el cucharón te levanta y te vuelca al lado de la olla, donde hierve
			C._area(e, a, at, 0.15, 0.5, {"radius": 1.2, "pull": 8.0})
			_marca(e, a, dir, 1.5, mano * 0.8, 0.6, 1.1, 0.5, {"linger": 1.8, "tick": 0.6})
		&"tapa": # se cae para adelante como una puerta: lo de lejos pega último y pega peor
			for k in 3:
				for j in range(-1, 2):
					_marca(e, a, dir, reach * (k + 1) / 3.0, j * 1.1, 0.1 + 0.1 * k, 0.7, 0.35 + 0.25 * k)
		&"zapateo": # siete taconazos donde caigan, todos cerca
			for k in 7:
				C._area(e, a, at + Vector3(randf_range(-1.3, 1.3), 0.0, randf_range(-1.3, 1.3)), 0.1 + 0.1 * k, 0.28, {"radius": 0.55})
		&"tablon": # una tabla entera cae atravesada adelante: no se esquiva de costado, se esquiva para atrás
			for j in range(-3, 4):
				_marca(e, a, dir, reach * 0.8, j * 0.85, 0.25, 0.6, 0.7, {"knockback": 4.0})
		&"bolita": # llega rodando y te da una vuelta alrededor antes de abrirse
			for k in 3:
				_marca(e, a, dir, (lejos - 1.4) * (k + 1) / 3.0, 0.0, 0.08 + 0.06 * k, 0.7, 0.35)
			for k in 7:
				C._area(e, a, _ronda(at, Vector3.FORWARD.signed_angle_to(-dir, Vector3.UP) + mano * TAU * k / 7.0, 1.4), 0.3 + 0.07 * k, 0.4, {"radius": 0.65})
			C._area(e, a, at, 1.0, 0.6, {"radius": 0.8})
		&"lanzazos": # tres lanzazos en abanico: a un lado, al otro y al medio
			for n in 3:
				var d := dir.rotated(Vector3.UP, deg_to_rad([24.0, -24.0, 0.0][n]))
				for k in 4:
					C._area(e, a, e.global_position + d * reach * (k + 1) / 4.0, 0.1 + 0.24 * n + 0.02 * k, 0.4, {"radius": 0.5})
		&"llavero": # sacude el manojo: siete llaves, ninguna a la misma velocidad
			for k in 7:
				var v := randf_range(8.0, 16.0)
				EnemyProjectile.fire(e, e.combatant, e.cast_point(), dir.rotated(Vector3.UP, deg_to_rad(-30.0 + 10.0 * k)), v, e.attack_damage(a) * 0.4, &"fisico",
					{"statuses": e.attack_statuses(a), "radius": 0.22, "life": reach / v})

extends RefCounted
## Los cuarenta golpes de las criaturas de las Salinas del Llanto (Reino Sumergido): dos por especie, ninguno repetido.
## En data: "shape": &"marea", "fx": cuál. Los veinte grandes están hechos de frentes de sal: la salmuera marca una línea en el
## piso, cristaliza de golpe y corta solo sobre lo que marcó. Cada especie la tiende, la repliega o la bifurca a su manera.
## Los veinte de cerca salen del cuerpo de cada una.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco
const ANCHO := 1.24 ## lo que mide de lado a lado un frente

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"descosido": _descosido(e, a, at, dir)
		&"boveda": _boveda(e, a, dir)
		&"campanadas": _campanadas(e, a, at, dir)
		&"delta": _delta(e, a, dir)
		&"octavas": _octavas(e, a, at, dir)
		&"pespunte": _pespunte(e, a, locked)
		&"vaho": _vaho(e, a, dir)
		&"estrella": _estrella(e, a, at, dir)
		&"cuentas": _cuentas(e, a, dir)
		&"pleamar": _pleamar(e, a, dir)
		&"encalado": _encalado(e, a, dir)
		&"rueda": _rueda(e, a, at, dir)
		&"valvas": _valvas(e, a, at, dir)
		&"hileras": _hileras(e, a, at, dir)
		&"procesion": _procesion(e, a, dir)
		&"llanto": _llanto(e, a, locked)
		&"peine": _peine(e, a, dir)
		&"censo": _censo(e, a, at, dir)
		&"mosaico": _mosaico(e, a, at, dir)
		&"reflujo": _reflujo(e, a, dir)
		_: _de_cerca(e, a, at, dir)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura. Marca lo primero que pega;
## lo que viene después trae su propia marca.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var base := e.global_position
	var largo := float(a.get("range", 10.0))
	var dir := V._flat(to).normalized()
	if dir == Vector3.ZERO:
		dir = e.facing()
	var at := V._clamped(e, a, base + V._flat(to))
	match StringName(a.fx):
		# --- los grandes: por dónde va a correr la sal
		&"descosido": return Telegraph.spawn(e, &"line", base, dir, largo, 4.6, col, w)
		&"boveda": return Telegraph.spawn(e, &"line", base, dir, largo, 6.4, col, w)
		&"delta": return Telegraph.spawn(e, &"cone", base, dir, largo, 84.0, col, w)
		&"vaho", &"pleamar", &"encalado": return Telegraph.spawn(e, &"line", base, dir, largo, 8.4, col, w)
		&"procesion": return Telegraph.spawn(e, &"line", base, dir, largo, 6.0, col, w)
		&"peine": return Telegraph.spawn(e, &"line", base, dir, largo, 9.0, col, w)
		&"cuentas", &"reflujo": return Telegraph.spawn(e, &"cone", base, dir, largo, 76.0, col, w)
		&"campanadas", &"estrella": return Telegraph.spawn(e, &"circle", at, dir, 4.8, 0.0, col, w)
		&"octavas", &"rueda", &"valvas": return Telegraph.spawn(e, &"circle", at, dir, 4.4, 0.0, col, w)
		&"hileras", &"censo", &"mosaico": return Telegraph.spawn(e, &"line", at - dir * 3.4, dir, 6.8, 6.8, col, w)
		&"pespunte", &"llanto": return Telegraph.spawn(e, &"circle", at, dir, 1.6, 0.0, col, w)
		# --- los de cerca
		&"puntada", &"pinza", &"garfio": return Telegraph.spawn(e, &"line", base, dir, largo, 0.9, col, w)
		&"minutero": return Telegraph.spawn(e, &"line", base, dir, largo, 0.6, col, w)
		&"diezmo": return Telegraph.spawn(e, &"line", base, dir, largo, 1.1, col, w)
		&"badajo", &"silbo", &"coletazo", &"sorbo": return Telegraph.spawn(e, &"cone", base, dir, largo, float(a.get("arc", 100.0)), col, w)
		&"asa": # los dos brazos se abren: el medio todavía está limpio
			Telegraph.spawn(e, &"cone", base, dir.rotated(Vector3.UP, 1.0), largo, 62.0, col, w, true)
			return Telegraph.spawn(e, &"cone", base, dir.rotated(Vector3.UP, -1.0), largo, 62.0, col, w)
		&"cuna": return Telegraph.spawn(e, &"cone", base, dir.rotated(Vector3.UP, 0.7), largo, 90.0, col, w)
		&"poro": return Telegraph.spawn(e, &"circle", base, dir, largo, 0.0, col, w)
		&"collar": return Telegraph.spawn(e, &"circle", base, dir, largo, 0.0, col, w)
		&"escama":
			for k in 4:
				Telegraph.spawn(e, &"line", base, dir.rotated(Vector3.UP, ESCAMAS[k]), largo, 0.6, col, w, true)
			return Telegraph.spawn(e, &"line", base, dir.rotated(Vector3.UP, ESCAMAS[4]), largo, 0.6, col, w)
		&"mordida":
			var lado := C._lado(dir) * 1.5
			Telegraph.spawn(e, &"line", base + dir * 3.3 - lado, lado, 3.0, 0.9, col, w, true)
			return Telegraph.spawn(e, &"line", base + dir * 0.9 - lado, lado, 3.0, 0.9, col, w)
		&"surco": return Telegraph.spawn(e, &"line", base + dir * largo - C._lado(dir) * 1.6, C._lado(dir), 3.2, 1.0, col, w)
		&"arcaduz": return Telegraph.spawn(e, &"circle", base + dir * 1.4, dir, 1.0, 0.0, col, w)
		&"dentellada": return Telegraph.spawn(e, &"line", base, dir, largo, 0.7, col, w)
		&"dedos": return Telegraph.spawn(e, &"circle", base + dir * 1.9, dir, 1.8, 0.0, col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.3, 0.0, col, w) # gota


# --- Lo que comparten: el frente de sal, y tres maneras de pegar de cerca ---

## Un frente de sal: marca la línea, espera `t` y cristaliza entre `inicio` y `fin`. Corta solo a quien está sobre la marca.
static func _frente(e: Enemy, a: Dictionary, inicio: Vector3, fin: Vector3, t: float, mult := 1.0) -> void:
	Telegraph.spawn(e, &"line", inicio, fin - inicio, inicio.distance_to(fin), ANCHO, EnemyFx.color(StringName(a.element)), t, true)
	V._later(e, t, func() -> void:
		EnemyAttacks.beam_visual(e, inicio + Vector3.UP * 0.34, fin + Vector3.UP * 0.34, StringName(a.element), 0.13)
		for i in 5:
			EnemyFx.burst(e, inicio.lerp(fin, i * 0.25), EnemyFx.color(StringName(a.element)), 6, 2.2)
		_cortar(e, a, inicio, fin, ANCHO * 0.5, mult))

## Pega a los que estén a menos de `medio` metros de la línea. Devuelve si alcanzó a alguien.
static func _cortar(e: Enemy, a: Dictionary, inicio: Vector3, fin: Vector3, medio: float, mult: float) -> bool:
	var toco := false
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var at := c.world_position()
		var p := Geometry3D.get_closest_point_to_segment(at, inicio, fin)
		if absf(at.y - p.y) < 1.7 and V._flat(at - p).length() <= medio:
			EnemyAttacks.strike(e, a, c, mult)
			toco = true
	return toco

## Una estocada de `ancho` metros desde `inicio` hasta `fin`. Con `t` mayor que cero, avisa antes.
static func _raya(e: Enemy, a: Dictionary, inicio: Vector3, fin: Vector3, ancho: float, t: float, mult: float) -> void:
	if t > 0.0:
		Telegraph.spawn(e, &"line", inicio, fin - inicio, inicio.distance_to(fin), ancho, EnemyFx.color(StringName(a.element)), t, true)
	V._later(e, t, func() -> void:
		EnemyFx.burst(e, fin + Vector3.UP * 0.8, EnemyFx.color(StringName(a.element)), 10, 3.0)
		_cortar(e, a, inicio, fin, ancho * 0.5 + 0.2, mult))

## Un barrido en abanico delante de la criatura. Lo que está más cerca que `desde` queda a salvo.
static func _abanico(e: Enemy, a: Dictionary, dir: Vector3, grados: float, largo: float, t: float, mult: float, desde := 0.0) -> void:
	if t > 0.0:
		Telegraph.spawn(e, &"cone", e.global_position, dir, largo, grados, EnemyFx.color(StringName(a.element)), t, true)
	V._later(e, t, func() -> void:
		EnemyFx.burst(e, e.global_position + dir * largo * 0.7 + Vector3.UP * 0.8, EnemyFx.color(StringName(a.element)), 16, 3.5)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - e.global_position
			var plano := V._flat(d)
			if absf(d.y) < 2.5 and plano.length() >= desde and plano.length() <= largo + 0.3 \
					and (plano.length() < 0.5 or dir.angle_to(plano.normalized()) <= deg_to_rad(grados) * 0.5):
				EnemyAttacks.strike(e, a, c, mult))

## Punto de un círculo acostado alrededor de `at`, contando desde `dir`.
static func _ronda(at: Vector3, dir: Vector3, ang: float, r: float) -> Vector3:
	return at + dir.rotated(Vector3.UP, ang) * r


# --- Los veinte grandes ---

## Alfiler rojo: tiró la costura al llegar y ahora la descose. El zigzag viene desde atrás del blanco hacia el alfiler.
static func _descosido(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var lejos := minf(V._flat(at - e.global_position).length() + 3.0, float(a.range))
	var paso := (lejos - 1.2) / 6.0
	for k in 6:
		var s := 1.8 if k % 2 == 0 else -1.8
		_frente(e, a, e.global_position + dir * (lejos - paso * k) + C._lado(dir) * s, e.global_position + dir * (lejos - paso * (k + 1)) - C._lado(dir) * s, 0.4 + 0.17 * k, 0.8)

## Basílica: levanta los dos muros de una nave, le va cruzando las nervaduras por encima y al final cae la clave, en el medio.
static func _boveda(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var largo := float(a.range)
	var lado := C._lado(dir) * 2.6
	for s: float in [-1.0, 1.0]:
		_frente(e, a, e.global_position + dir * 1.5 + lado * s, e.global_position + dir * largo + lado * s, 0.45)
	for k in 4:
		var p := e.global_position + dir * (2.2 + (largo - 3.0) * k / 3.0)
		_frente(e, a, p - lado, p + lado, 1.0 + 0.24 * k, 0.8)
	C._area(e, a, e.global_position + dir * (largo + 1.4) * 0.5, 2.25, 1.4, {"radius": 2.2, "knockback": 7.0})

## Bogavante: el blanco queda parado en el centro del reloj. La aguja larga da seis campanadas y la corta va atrás, más despacio.
static func _campanadas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 6:
		_frente(e, a, _ronda(at, dir, -TAU * k / 6.0, 0.9), _ronda(at, dir, -TAU * k / 6.0, 4.8), 0.45 + 0.26 * k, 0.75)
	for k in 2:
		_frente(e, a, _ronda(at, dir, PI - TAU * k / 12.0, 0.4), _ronda(at, dir, PI - TAU * k / 12.0, 2.6), 0.6 + 0.8 * k)
	C._area(e, a, at, 2.1, 0.9, {"radius": 1.1})

## Cántaro mudo: lo que calló corre por el piso como un río. Un brazo, después dos, después cuatro. Entre brazo y brazo hay isla.
static func _delta(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var tramo := float(a.range) / 3.0
	var fuentes := [[e.global_position, dir]]
	for k in 3:
		var siguen := []
		for f: Array in fuentes:
			var desde: Vector3 = f[0]
			var rumbo: Vector3 = f[1]
			var hasta := desde + rumbo * tramo
			_frente(e, a, desde, hasta, 0.35 + 0.4 * k, 1.1 - 0.15 * k)
			for s: float in [-1.0, 1.0]:
				siguen.append([hasta, rumbo.rotated(Vector3.UP, s * (0.48 if k == 0 else 0.3))])
		fuentes = siguen

## Caracola: la misma nota en tres octavas. Triángulo, cuadrado y hexágono, cada uno por fuera del otro; la última vuelve al medio.
static func _octavas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 3:
		var n: int = [3, 4, 6][k]
		var r: float = [1.5, 3.1, 4.6][k]
		for i in n:
			_frente(e, a, _ronda(at, dir, TAU * i / n, r), _ronda(at, dir, TAU * (i + 1) / n, r), 0.4 + 0.45 * k, 0.75)
	C._area(e, a, at, 1.85, 1.0, {"radius": 1.7, "knockback": 5.0})

## Ermitaño: cose a máquina detrás del blanco. Cada puntada nace donde terminó la anterior y apunta a donde está ahora: hay que doblar.
static func _pespunte(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var aguja := [e.global_position + V._dir(e, locked) * 1.2]
	for k in 5:
		V._later(e, 0.05 + 0.32 * k, func() -> void:
			var desde: Vector3 = aguja[0]
			var paso := V._flat(C._ahora(e, a, locked) - desde).limit_length(3.4)
			if paso.length() < 1.0:
				paso = V._dir(e, locked) * 1.0
			aguja[0] = desde + paso
			_frente(e, a, desde, desde + paso, 0.42, 0.65))

## Esponja: tres bocanadas que salen anchas y se van achicando. Donde se corta el vaho el piso queda caliente un rato.
static func _vaho(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	for k in 3:
		var p := e.global_position + dir * (2.4 + 2.9 * k)
		var medio := C._lado(dir) * (4.2 - 1.3 * k)
		var t := 0.4 + 0.55 * k
		_frente(e, a, p - medio, p + medio, t, 0.85)
		for s: float in [-1.0, 0.0, 1.0]:
			C._area(e, a, p + medio * s * 0.7, t + 0.1, 0.3, {"radius": 1.0, "linger": 2.4, "tick": 0.6})

## Estrella manca: cae abierta con cuatro brazos y deja un hueco. El quinto llega tarde, y llega justo ahí.
static func _estrella(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var falta := randi() % 5
	for k in 5:
		var ang := TAU * k / 5.0
		if k != falta:
			_frente(e, a, at, _ronda(at, dir, ang, 4.8), 0.5, 0.9)
			continue
		for s: float in [-0.24, 0.0, 0.24]: # la mano: tres dedos donde iba un brazo
			_frente(e, a, _ronda(at, dir, ang, 0.8), _ronda(at, dir, ang + s, 5.0), 1.45, 0.9)

## Garrafa: larga cinco cuentas rodando. Donde se paran quedan enhebradas, y el hilo cristaliza de una punta a la otra.
static func _cuentas(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var largo := float(a.range)
	var paran := []
	for k in 5:
		var d := dir.rotated(Vector3.UP, 0.3 * (k - 2))
		paran.append(e.global_position + d * largo * (0.62 if k % 2 == 0 else 0.86))
		EnemyProjectile.fire(e, e.combatant, e.global_position + Vector3.UP * 0.7 + d * 0.6, d, 9.0, e.attack_damage(a) * 0.6, StringName(a.element),
			{"statuses": e.attack_statuses(a), "radius": 0.35, "life": largo * (0.62 if k % 2 == 0 else 0.86) / 9.0})
	for k in 4:
		_frente(e, a, paran[k], paran[k + 1], 1.15 + 0.16 * k)

## Madre de la salmuera: la marea sube en cuatro renglones, se queda arriba un suspiro y baja llevándose lo que encuentre.
static func _pleamar(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var largo := float(a.range)
	var medio := C._lado(dir) * 4.2
	for k in 4:
		var p := e.global_position + dir * largo * (k + 1) / 4.0
		_frente(e, a, p - medio, p + medio, 0.4 + 0.3 * k, 0.8)
	for k in 3: # la bajada arrastra hacia el altar
		var p := e.global_position + dir * largo * (3 - k) / 4.0
		for j in 3:
			C._area(e, a, p + medio * (j - 1) * 0.7, 1.9 + 0.25 * k, 0.35, {"radius": 1.6, "pull": 7.0})

## Manta de cal: cuatro brochazos cruzados, uno por lado. Lo pintado queda fresco y quema: hay que ir leyendo qué pared falta.
static func _encalado(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var tramo := (float(a.range) - 2.0) / 4.0
	for k in 4:
		var s := 1.0 if k % 2 == 0 else -1.0
		var p := e.global_position + dir * (2.0 + tramo * k)
		var de := p - C._lado(dir) * s * 0.4
		var hasta := p + C._lado(dir) * s * 4.2 + dir * tramo
		_frente(e, a, de, hasta, 0.35 + 0.35 * k, 0.9)
		for i in 3:
			C._area(e, a, de.lerp(hasta, (i + 0.5) / 3.0), 0.45 + 0.35 * k, 0.3, {"radius": 0.85, "linger": 2.0, "tick": 0.7})

## Noria: los rayos de la rueda, acostados en el piso. Dan tres cuartos de vuelta de a saltos y hay que girar con ellos.
static func _rueda(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var giro := 1.0 if randf() < 0.5 else -1.0
	for v in 4:
		for k in 2:
			var ang := giro * (TAU * v / 12.0) + PI * 0.5 * k
			_frente(e, a, _ronda(at, dir, ang, 4.4), _ronda(at, dir, ang + PI, 4.4), 0.45 + 0.45 * v, 0.75)

## Ostra: dos valvas de tres tramos se cierran sobre el blanco, cada vez más juntas. La única salida es la charnela, del lado de ella.
static func _valvas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for v in 3:
		var r := 4.3 - 1.4 * v
		for s: float in [-1.0, 1.0]:
			for k in 3:
				_frente(e, a, _ronda(at, dir, s * 0.8 * k, r), _ronda(at, dir, s * 0.8 * (k + 1), r), 0.4 + 0.42 * v, 0.7 + 0.15 * v)

## Pepino de marfil: el maxilar baja con sus dientes en los pares, la mandíbula sube por los huecos, y cuando encastran, aprieta.
static func _hileras(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 5:
		var x := C._lado(dir) * (k - 2) * 1.45
		if k % 2 == 0:
			_frente(e, a, at + dir * 3.4 + x, at - dir * 0.6 + x, 0.45, 0.8)
		else:
			_frente(e, a, at - dir * 3.4 + x, at + dir * 0.6 + x, 1.0, 0.8)
	_frente(e, a, at - C._lado(dir) * 3.4, at + C._lado(dir) * 3.4, 1.6, 1.2)

## Pez exvoto: tres filas de promesantes que avanzan al mismo paso, pero no juntas. Siempre hay un carril que acaba de pasar.
static func _procesion(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var tramo := float(a.range) / 5.0
	for fila in 3:
		var tarda: float = [0.45, 0.0, 0.9][fila]
		var carril := e.global_position + C._lado(dir) * (fila - 1) * 2.0
		for k in 5:
			_frente(e, a, carril + dir * tramo * k, carril + dir * tramo * (k + 0.9), 0.35 + 0.3 * k + tarda, 0.65)

## Pez lágrima: cinco lágrimas, cada una donde estabas recién y más grande que la anterior. La punta mira de dónde viene el llanto.
static func _llanto(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 5:
		V._later(e, 0.36 * k, func() -> void:
			var at := C._ahora(e, a, locked)
			var d := V._dir(e, at)
			var r := 0.8 + 0.35 * k
			for s: float in [-1.0, 1.0]:
				_frente(e, a, at - d * r * 1.5, at + (d * 0.4 + C._lado(d) * s) * r, 0.55, 0.5 + 0.1 * k)
			C._area(e, a, at + d * r * 0.4, 0.55, 0.3 + 0.08 * k, {"radius": r * 0.8}))

## Rastrillo ciego: cinco surcos parejos de punta a punta, y una segunda pasada por los camellones que quedaron.
static func _peine(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var largo := float(a.range)
	for k in 5:
		var x := C._lado(dir) * (k - 2) * 2.1
		_frente(e, a, e.global_position + dir + x, e.global_position + dir * largo + x, 0.45)
		if k < 4:
			var y := x + C._lado(dir) * 1.05
			_frente(e, a, e.global_position + dir * largo + y, e.global_position + dir + y, 1.2)

## Recaudador: te cerca la casa por tres lados y te deja uno sin cobrar. Después cuenta a los que se quedaron adentro.
static func _censo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var libre := randi() % 4
	var esquina := func(k: int) -> Vector3: return _ronda(at, dir, PI * 0.25 + PI * 0.5 * k, 4.4)
	for k in 4:
		if k != libre:
			_frente(e, a, esquina.call(k), esquina.call(k + 1), 0.4 + 0.12 * k)
	for k in 2:
		_frente(e, a, esquina.call(k), esquina.call(k + 2), 1.35 + 0.35 * k, 1.1)
	C._area(e, a, at, 2.1, 0.8, {"radius": 2.0})

## Salamanquesa: embaldosa el piso en damero, una baldosa de canto y la otra atravesada. Primero suenan las pares y después las otras.
static func _mosaico(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for i in 3:
		for j in 3:
			var p := at + dir * (i - 1) * 2.3 + C._lado(dir) * (j - 1) * 2.3
			var par := (i + j) % 2 == 0
			var medio := (dir if par else C._lado(dir)) * 1.1
			_frente(e, a, p - medio, p + medio, 0.45 if par else 1.05, 0.9)

## Sifón: primero se bebe la orilla, en arcos que vienen de lejos y arrastran. Cuando se llena, devuelve todo en tres chorros.
static func _reflujo(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var largo := float(a.range)
	var base := e.global_position
	for k in 3:
		var r := largo * (1.0 - 0.28 * k)
		for i in 3:
			var ang := 0.42 * (i - 1.5)
			_frente(e, a, _ronda(base, dir, ang, r), _ronda(base, dir, ang + 0.42, r), 0.4 + 0.3 * k, 0.6)
		C._area(e, a, base + dir * r, 0.45 + 0.3 * k, 0.15, {"radius": 2.4, "pull": 8.0})
	for i in 3:
		var d := dir.rotated(Vector3.UP, 0.4 * (i - 1))
		_frente(e, a, base + d, base + d * largo, 1.75, 1.2)


# --- Los veinte de cerca ---

const ESCAMAS: Array[float] = [-0.96, -0.48, 0.0, 0.48, 0.96] ## hacia dónde salen las latas del pez exvoto

static func _de_cerca(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var base := e.global_position
	var lado := C._lado(dir)
	var largo := float(a.get("range", 3.0))
	match StringName(a.fx):
		&"puntada": # entra, sale y vuelve a entrar un paso al costado: tres agujazos finos
			for k in 3:
				var x: Vector3 = lado * [0.0, 1.0, -1.0][k]
				_raya(e, a, base + x, base + x + dir * largo, 0.7, 0.35 * k, 0.6)
		&"badajo": # el badajo pega de frente y el bronce contesta en redondo
			_abanico(e, a, dir, float(a.get("arc", 90.0)), largo, 0.0, 1.0)
			C._area(e, a, base, 0.55, 0.5, {"radius": largo + 0.4, "knockback": 6.0})
		&"minutero": # la pinza chica toca donde estás y la grande cobra ahí mismo, un segundo después
			_raya(e, a, base, base + dir * largo, 0.6, 0.0, 0.35)
			C._area(e, a, C._ahora(e, a, at), 0.55, 1.2, {"radius": 1.5, "knockback": 5.0})
		&"asa": # abraza de los costados al medio: el medio es lo último que se cierra
			for s: float in [-1.0, 1.0]:
				_abanico(e, a, dir.rotated(Vector3.UP, s), 62.0, largo, 0.0, 0.7)
			_abanico(e, a, dir, 56.0, largo, 0.45, 1.1)
		&"silbo": # la nota nace a un metro de la boca: pegado a la concha no se oye
			EnemyAttacks.beam_visual(e, base + dir * 1.4 + Vector3.UP * 0.7, base + dir * largo + Vector3.UP * 0.7, StringName(a.element), 0.1)
			_abanico(e, a, dir, float(a.get("arc", 44.0)), largo, 0.0, 1.0, 1.4)
		&"pinza": # dos puntazos en cruz, uno de cada hombro
			for s: float in [1.0, -1.0]:
				_raya(e, a, base + lado * s * 0.8, base + dir * largo - lado * s * 0.8, 0.7, 0.0 if s > 0.0 else 0.3, 0.75)
		&"poro": # aspira todo lo que hay cerca y al rato lo devuelve hirviendo
			C._area(e, a, base, 0.0, 0.25, {"radius": largo, "pull": 7.0, "statuses": []})
			C._area(e, a, base, 0.75, 1.0, {"radius": 2.1, "knockback": 6.0})
		&"garfio": # la mano ajena te trae de lejos y el brazo propio te saluda
			if _cortar(e, a, base, base + dir * largo, 0.65, 0.5):
				C._area(e, a, base + dir * 1.2, 0.05, 0.1, {"radius": largo, "pull": 9.0, "statuses": []})
			_abanico(e, a, dir, 110.0, 2.4, 0.5, 0.9)
		&"collar": # el hilo de cuentas da la vuelta por afuera y se ciñe
			for k in 9:
				C._area(e, a, _ronda(base, dir, TAU * k / 9.0, largo - 0.7), 0.12, 0.6, {"radius": 0.8, "pull": 3.0})
			C._area(e, a, base, 0.72, 0.9, {"radius": largo - 1.4})
		&"cuna": # el vaivén: de un lado, del otro y otra vez; se pasa con el mismo ritmo
			for k in 3:
				_abanico(e, a, dir.rotated(Vector3.UP, 0.7 if k % 2 == 0 else -0.7), 90.0, largo, 0.4 * k, 0.65)
		&"coletazo": # la brocha da casi la vuelta entera, pero pasa por arriba del que se metió bajo la panza
			_abanico(e, a, dir, float(a.get("arc", 230.0)), largo, 0.0, 1.0, 1.5)
			for k in 4:
				C._area(e, a, _ronda(base, dir, -1.2 + 0.8 * k, largo - 0.7), 0.1, 0.2, {"radius": 0.8, "linger": 1.6, "tick": 0.6})
		&"arcaduz": # tres baldes por turno, cada uno un paso más lejos que el anterior
			for k in 3:
				C._area(e, a, base + dir * (1.4 + 1.3 * k), 0.02 + 0.22 * k, 0.6 + 0.1 * k, {"radius": 1.0})
		&"mordida": # los dientes de adelante y los de atrás primero; después se juntan
			for d: float in [0.9, 3.3]:
				_raya(e, a, base + dir * d - lado * 1.5, base + dir * d + lado * 1.5, 0.9, 0.0, 0.5)
			_raya(e, a, base + dir * 2.1 - lado * 1.5, base + dir * 2.1 + lado * 1.5, 1.5, 0.28, 1.1)
		&"dentellada": # escupe un diente; si no te encuentra queda clavado y revienta
			EnemyProjectile.fire(e, e.combatant, e.cast_point(), dir, 12.0, e.attack_damage(a) * 0.7, StringName(a.element),
				{"statuses": e.attack_statuses(a), "radius": 0.3, "life": largo / 12.0})
			C._area(e, a, base + dir * largo, 0.85, 0.8, {"radius": 1.5, "knockback": 3.0})
		&"escama": # cinco latas en abanico: entre lata y lata entra una persona
			for ang: float in ESCAMAS:
				_raya(e, a, base, base + dir.rotated(Vector3.UP, ang) * largo, 0.6, 0.0, 0.9)
		&"gota": # cae sobre el blanco y salpica en diagonal, para el lado que se le antoja
			C._area(e, a, at, 0.0, 0.8, {"radius": 1.3})
			var d := dir.rotated(Vector3.UP, PI * 0.25 if randf() < 0.5 else -PI * 0.25)
			_raya(e, a, at - d * 2.4, at + d * 2.4, 0.8, 0.4, 0.7)
		&"surco": # clava lejos y tira para su lado: tres renglones que se te vienen encima
			for k in 3:
				var p := base + dir * (largo - 1.1 * k)
				_raya(e, a, p - lado * 1.6, p + lado * 1.6, 1.0, 0.2 * k, 0.65)
		&"diezmo": # si el embudo te toca, cobra: lo que te saca se lo queda
			if _cortar(e, a, base, base + dir * largo, 0.7, 1.0):
				e.combatant.heal(e.combatant.max_health() * 0.04)
				EnemyAttacks.beam_visual(e, base + dir * largo + Vector3.UP, e.cast_point(), StringName(a.element), 0.06)
		&"dedos": # apoya cinco yemas y cierra la mano
			for k in 5:
				C._area(e, a, base + dir * 1.9 + dir.rotated(Vector3.UP, 0.6 * (k - 2)) * 1.3, 0.0, 0.55, {"radius": 0.5})
			C._area(e, a, base + dir * 1.9, 0.38, 0.8, {"radius": 1.1})
		&"sorbo": # chupa en embudo y muerde lo que le llegue a la boca
			C._area(e, a, base + dir * largo * 0.55, 0.0, 0.25, {"radius": largo * 0.5, "pull": 8.0, "statuses": []})
			C._area(e, a, base + dir * 1.2, 0.5, 1.1, {"radius": 1.4, "knockback": 4.0})

extends RefCounted
## Los cuarenta golpes de las criaturas del Mirador de las Lentes (Cordillera de Cristal): dos por especie, uno de cerca
## y uno grande, ninguno repetido. Todo es luz que pasa por un vidrio, o vidrio que cae. En data: "shape": &"lente", "fx": cuál.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"talla": _talla(e, a, locked)
		&"escondida": _escondida(e, a, locked)
		&"solar": _solar(e, a, locked)
		&"espectro": _espectro(e, a, locked)
		&"mira": _mira(e, a, locked)
		&"escamas": _escamas(e, a, locked)
		&"vetas": _vetas(e, a, locked)
		&"rebote": _rebote(e, a, locked)
		&"grabado": _grabado(e, a, locked)
		&"vuelta": _vuelta(e, a, locked)
		&"zigzag": _zigzag(e, a, locked)
		&"vitral": _vitral(e, a, locked)
		&"monedas": _monedas(e, a, locked)
		&"rayos": _rayos(e, a, locked)
		&"cortina": _cortina(e, a, locked)
		&"gotera": _gotera(e, a, locked)
		&"espiral": _espiral(e, a, locked)
		&"pesca": _pesca(e, a, locked)
		&"lustre": _lustre(e, a, locked)
		&"copias": _copias(e, a, locked)
		_: _de_cerca(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var size := float(a.get("radius", 2.0))
	var dir := V._flat(to).normalized()
	if dir.is_zero_approx():
		dir = e.facing()
	var aqui := e.global_position
	match StringName(a.fx):
		&"empujon": return Telegraph.spawn(e, &"line", aqui, dir, reach, 1.6, col, w)
		&"picotazo", &"punzadas", &"vuelta": return Telegraph.spawn(e, &"line", aqui, dir, reach, 1.0, col, w)
		&"mira": return Telegraph.spawn(e, &"line", aqui, dir, reach, 0.5, col, w)
		&"espectro": return Telegraph.spawn(e, &"line", aqui, dir, reach, 1.2, col, w)
		&"zigzag", &"rebote": return Telegraph.spawn(e, &"line", aqui, dir, reach, 3.2, col, w)
		&"astas": return Telegraph.spawn(e, &"cone", aqui, dir, reach, 140.0, col, w)
		&"abanico", &"ventanazo": return Telegraph.spawn(e, &"cone", aqui, dir, reach, 90.0, col, w)
		&"vetas": return Telegraph.spawn(e, &"cone", aqui, dir, reach, 80.0, col, w)
		&"pulido", &"polvo", &"cruzada", &"tapa", &"pataleo", &"descuelgue", &"mazazo", &"cintas":
			return Telegraph.spawn(e, &"cone", aqui, dir, reach, float(a.get("arc", 60.0)), col, w)
		&"escamas": return Telegraph.spawn(e, &"circle", aqui, dir, 5.5, 0.0, col, w)
		&"rayos", &"chispas": return Telegraph.spawn(e, &"circle", aqui, dir, reach, 0.0, col, w)
		&"latido": return Telegraph.spawn(e, &"circle", aqui, dir, 3.0, 0.0, col, w)
		&"talla", &"vitral", &"copias", &"cortina", &"gotera", &"escondida": size = 4.5
		&"espiral", &"lustre": size = 4.8
		&"grabado", &"monedas", &"martillo": size = 3.0
		&"foco", &"goterazo", &"solar", &"pesca": size = 2.2
		&"retraso": size = 1.4
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, aqui + dir * reach), dir, size, 0.0, col, w)


static func _elem(a: Dictionary) -> StringName:
	return StringName(a.get("element", "arcano"))

## Punto de un círculo acostado alrededor de `at`.
static func _ronda(at: Vector3, ang: float, r: float) -> Vector3:
	return at + Vector3.FORWARD.rotated(Vector3.UP, ang) * r

## Un rayo de luz que quema todo el tramo a los `t` segundos.
static func _rayo(e: Enemy, a: Dictionary, desde: Vector3, hasta: Vector3, t: float, mult := 0.5, r := 0.7, extra := {}) -> void:
	var n := maxi(2, ceili(V._flat(hasta - desde).length() / 1.5))
	for i in n:
		var p := {"radius": r}
		p.merge(extra)
		C._area(e, a, desde.lerp(hasta, (i + 1.0) / n), t, mult, p)
	V._later(e, t, func() -> void: EnemyAttacks.beam_visual(e, desde + Vector3.UP, hasta + Vector3.UP, _elem(a), 0.06))


## Copia del tallador: tres cortes en el aire que se cruzan sobre el blanco, y la lente cae en el medio.
static func _talla(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * PI
	for k in 3:
		var d := Vector3.FORWARD.rotated(Vector3.UP, turn + PI * k / 3.0)
		_rayo(e, a, at - d * 3.5, at + d * 3.5, 0.4 + 0.35 * k, 0.45, 0.6)
	C._area(e, a, at, 1.6, 1.1, {"radius": 2.2, "knockback": 6.0})

## Copia del niño: hay cuatro escondites alrededor del blanco. Tres son de mentira; del cuarto sale corriendo y te cruza.
static func _escondida(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	var sale := randi() % 4
	for k in 4:
		var p := _ronda(at, turn + TAU * k / 4.0, 3.5)
		if k == sale:
			C._area(e, a, p, 1.3, 1.0, {"radius": 1.6, "knockback": 5.0})
			_rayo(e, a, p, at + (at - p), 1.45, 0.6, 0.7)
		else:
			C._area(e, a, p, 0.55, 0.25, {"radius": 0.9})

## Lupa: junta el sol en un punto y lo arrastra detrás del blanco. Cada vez más chico, cada vez quema más.
static func _solar(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var foco := {"at": V._clamped(e, a, locked)}
	for k in 5:
		V._later(e, 0.4 * k, func() -> void:
			foco.at += V._flat(C._ahora(e, a, locked) - foco.at).limit_length(1.8)
			EnemyAttacks.beam_visual(e, foco.at + Vector3.UP * 6.0, foco.at, _elem(a), 0.05 + 0.03 * k)
			C._area(e, a, foco.at, 0.45, 0.35 + 0.1 * k, {"radius": 1.4 - 0.15 * k, "linger": 1.4, "tick": 0.5}))

## Prisma: un rayo blanco hasta el blanco, y del otro lado sale abierto en tres colores.
static func _espectro(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var at := V._clamped(e, a, locked)
	_rayo(e, a, e.global_position, at, 0.35, 0.6, 0.6)
	for s: float in [-1.0, 0.0, 1.0]:
		var d := dir.rotated(Vector3.UP, deg_to_rad(28.0) * s)
		_rayo(e, a, at, at + d * 6.0, 0.75 + 0.12 * (s + 1.0), 0.5, 0.6)

## Anteojo: apunta, corrige y tira. Tres veces, y cada tiro pega más que el anterior.
static func _mira(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 3:
		V._later(e, 0.6 * k, func() -> void:
			var blanco := C._ahora(e, a, locked) + Vector3.UP * 0.8
			var desde := e.cast_point()
			EnemyAttacks.beam_visual(e, desde, blanco, _elem(a), 0.015)
			V._later(e, 0.35, func() -> void:
				EnemyProjectile.fire(e, e.combatant, desde, blanco - desde, 30.0, e.attack_damage(a) * (0.5 + 0.3 * k), _elem(a),
					{"statuses": e.attack_statuses(a), "radius": 0.25, "life": 1.0})))

## Polilla: gira sobre sí misma y las escamas caen en espiral; el polvo queda brillando en el piso.
static func _escamas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var turn := randf() * TAU
	var centro := e.global_position
	for k in 10:
		C._area(e, a, _ronda(centro, turn + k * 0.9, 1.5 + 0.35 * k), 0.3 + 0.15 * k, 0.35, {"radius": 1.0, "linger": 2.0, "tick": 0.5})

## Cuarzo: las vetas se abren en el piso en tres direcciones y el cristal sube de a poco por cada una.
static func _vetas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	for s: float in [-1.0, 0.0, 1.0]:
		var d := dir.rotated(Vector3.UP, deg_to_rad(35.0) * s)
		for i in 6:
			C._area(e, a, e.global_position + d * (1.5 + 1.5 * i), 0.35 + 0.12 * i, 0.55, {"radius": 0.8, "knockback": 2.0})
		C._area(e, a, e.global_position + d * 10.5, 1.2, 0.8, {"radius": 1.5})

## Muela: rebota tres veces camino al blanco, de un lado al otro, y cada golpe es más grande.
static func _rebote(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var desde := e.global_position
	var lado := C._lado(V._dir(e, locked))
	for k in 3:
		var t := (k + 1) / 3.0
		var p := desde.lerp(at, t) + lado * (1.6 if k % 2 == 0 else -1.6) * (1.0 - t)
		C._area(e, a, p, 0.45 + 0.35 * k, 0.5 + 0.25 * k, {"radius": 1.0 + 0.4 * k, "knockback": 3.0 + 2.0 * k})

## Buril: cae clavado sobre el blanco y graba una cruz en el piso desde ahí.
static func _grabado(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * PI
	C._area(e, a, at, 0.9, 0.9, {"radius": 1.2})
	for k in 2:
		var d := Vector3.FORWARD.rotated(Vector3.UP, turn + PI * 0.5 * k)
		for i in 7:
			C._area(e, a, at + d * (i - 3) * 0.9, 1.1 + 0.45 * k + 0.05 * i, 0.4, {"radius": 0.55, "linger": 1.0, "tick": 0.5})

## Reflejo: lo que tira llega hasta donde estabas y vuelve por el mismo camino, un poco más fuerte.
static func _vuelta(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var desde := e.cast_point()
	var hasta := C._ahora(e, a, locked) + Vector3.UP * 0.8
	var vuelo := desde.distance_to(hasta) / 14.0
	var tiro := func(f: Vector3, t: Vector3, mult: float) -> void:
		EnemyProjectile.fire(e, e.combatant, f, t - f, 14.0, e.attack_damage(a) * mult, _elem(a),
			{"statuses": e.attack_statuses(a), "radius": 0.45, "life": vuelo})
	tiro.call(desde, hasta, 0.6)
	V._later(e, vuelo + 0.3, func() -> void: tiro.call(hasta, desde, 0.8))

## Zorro: llega en zigzag, cada quiebre de un lado distinto, y el último derecho al blanco.
static func _zigzag(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lejos := V._flat(V._clamped(e, a, locked) - e.global_position).length()
	for k in 5:
		var t := (k + 1) / 5.0
		var quiebre := (1.4 if k % 2 == 0 else -1.4) if k < 4 else 0.0
		C._area(e, a, e.global_position + dir * lejos * t + C._lado(dir) * quiebre, 0.25 + 0.12 * k, 0.55, {"radius": 1.0, "knockback": 3.0})

## Ciervo: un vitral de cuatro por cuatro sobre el blanco. Primero se encienden los cuadros blancos y después los negros.
static func _vitral(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	for i in 4:
		for j in 4:
			C._area(e, a, at + dir * (i - 1.5) * 2.0 + side * (j - 1.5) * 2.0, 1.0 if (i + j) % 2 == 0 else 1.7, 0.6, {"radius": 1.0})

## Halo: suelta tres anillos de luz, uno por vez, donde estés. Adentro del anillo no quema.
static func _monedas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 3:
		V._later(e, 0.5 * k, func() -> void:
			var p := C._ahora(e, a, locked)
			for i in 8:
				C._area(e, a, _ronda(p, TAU * i / 8.0, 2.2), 0.55, 0.45, {"radius": 0.8}))

## Ojo de buey: seis rayos para todos lados desde la ventana, y después otros seis en los huecos.
static func _rayos(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 12.0))
	for w in 2:
		for k in 6:
			var d := dir.rotated(Vector3.UP, TAU * k / 6.0 + w * PI / 6.0)
			_rayo(e, a, e.global_position + d, e.global_position + d * reach, 0.6 + 0.7 * w, 0.5, 0.6)

## Aurora: baja una cortina de luz de lado a lado sobre el blanco. Tiene un solo hueco.
static func _cortina(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var side := C._lado(V._dir(e, locked))
	var hueco := randi_range(1, 7)
	for i in 9:
		if i == hueco:
			continue
		var p := at + side * (i - 4) * 1.8
		C._area(e, a, p, 1.5, 0.9, {"radius": 1.0, "knockback": 4.0})
		V._later(e, 1.5, func() -> void: EnemyAttacks.beam_visual(e, p + Vector3.UP * 5.0, p, _elem(a), 0.08))

## Gota: llueve alrededor del blanco. Cada gota es una lupa: el borde apenas calienta, el centro quema.
static func _gotera(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	for k in 8:
		var p := at + Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0))
		var t := 0.4 + 0.17 * k
		C._area(e, a, p, t, 0.2, {"radius": 1.6})
		C._area(e, a, p, t, 0.7, {"radius": 0.6})

## Caracol: una espiral que se cierra desde afuera hacia el blanco, y en el medio te chupa.
static func _espiral(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	for k in 14:
		C._area(e, a, _ronda(at, turn + k * 0.75, 5.0 - 0.33 * k), 0.3 + 0.1 * k, 0.4, {"radius": 0.8})
	C._area(e, a, at, 1.85, 0.9, {"radius": 1.6, "pull": 6.0})

## Garza: pica tres veces donde estés, como en el agua. El último picotazo te saca.
static func _pesca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 3:
		V._later(e, 0.55 * k, func() -> void:
			var p := C._ahora(e, a, locked)
			EnemyAttacks.beam_visual(e, e.cast_point(), p + Vector3.UP * 0.3, _elem(a), 0.04)
			if k < 2:
				C._area(e, a, p, 0.35, 0.7, {"radius": 0.9})
			else:
				C._area(e, a, p, 0.35, 1.0, {"radius": 2.0, "pull": 5.0}))

## Velo: lustra de un lado al otro sobre el blanco, ida y vuelta.
static func _lustre(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	var side := C._lado(dir)
	for pasada in 2:
		for i in 6:
			var x := (i - 2.5) * 1.4 * (1.0 if pasada == 0 else -1.0)
			for j in 3:
				C._area(e, a, at + side * x + dir * (j - 1) * 1.6, 0.4 + 0.11 * i + 0.9 * pasada, 0.35, {"radius": 0.8})

## Marco: aparecen tres copias alrededor del blanco y cada una le tira hacia adentro, de a una.
static func _copias(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	for k in 3:
		var p := _ronda(at, turn + TAU * k / 3.0, 4.0)
		C._area(e, a, p, 0.4, 0.2, {"radius": 0.7})
		_rayo(e, a, p, at + (at - p) * 0.5, 0.9 + 0.3 * k, 0.55, 0.7)


## Marca de un golpe de cerca: `f` metros hacia adelante, `s` al costado, a los `t` segundos, de radio `r`.
static func _marca(e: Enemy, a: Dictionary, dir: Vector3, f: float, s: float, t: float, r: float, mult := 0.6, extra := {}) -> void:
	var p := {"radius": r}
	p.merge(extra)
	C._area(e, a, e.global_position + dir * f + C._lado(dir) * s, t, mult, p)

## El golpe corto de cada especie.
static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	var mano := 1.0 if randf() < 0.5 else -1.0
	match StringName(a.fx):
		&"pulido": # pule en redondo delante suyo y termina con la palma
			var centro := dir * reach * 0.6
			for k in 6:
				var g := centro + Vector3.FORWARD.rotated(Vector3.UP, mano * TAU * k / 6.0) * 1.0
				C._area(e, a, e.global_position + g, 0.1 + 0.08 * k, 0.3, {"radius": 0.6})
			_marca(e, a, dir, reach * 0.8, 0.0, 0.7, 1.1, 0.8, {"knockback": 6.0})
		&"pataleo": # un pie, el otro, y los dos puños al piso
			_marca(e, a, dir, 0.8, 0.5, 0.15, 0.6, 0.4)
			_marca(e, a, dir, 0.8, -0.5, 0.4, 0.6, 0.4)
			_marca(e, a, dir, reach * 0.7, 0.0, 0.7, 1.2, 0.8, {"knockback": 4.0})
		&"foco": # el círculo de luz se achica sobre el blanco hasta quemar
			C._area(e, a, at, 0.2, 0.15, {"radius": 2.4})
			C._area(e, a, at, 0.5, 0.3, {"radius": 1.4})
			C._area(e, a, at, 0.8, 1.2, {"radius": 0.6})
		&"abanico": # cinco rayos que barren de un lado al otro
			for k in 5:
				var d := dir.rotated(Vector3.UP, mano * deg_to_rad(-40.0 + 20.0 * k))
				_rayo(e, a, e.global_position, e.global_position + d * reach, 0.15 + 0.1 * k, 0.45, 0.5)
		&"empujon": # los tubos salen de golpe y lo último te tira lejos
			for k in 4:
				_marca(e, a, dir, reach * (k + 1) / 4.0, 0.0, 0.12 + 0.05 * k, 0.7, 0.4 if k < 3 else 0.9, {"knockback": 8.0} if k == 3 else {})
		&"polvo": # la nube se abre adelante y queda brillando
			for k in 3:
				for i in k + 2:
					_marca(e, a, dir, reach * (k + 1) / 3.0, (i - (k + 1) * 0.5) * 1.1, 0.2 + 0.1 * k, 0.7, 0.25, {"linger": 1.5, "tick": 0.5})
		&"martillo": # los dos puños juntos, y la onda sale en anillo
			C._area(e, a, at, 0.4, 1.0, {"radius": 1.4, "knockback": 5.0})
			for k in 8:
				C._area(e, a, _ronda(at, TAU * k / 8.0, 2.4), 0.65, 0.4, {"radius": 0.8})
		&"chispas": # da una vuelta largando chispas y sale derecho
			for k in 8:
				C._area(e, a, e.global_position + dir.rotated(Vector3.UP, mano * TAU * k / 8.0) * 1.6, 0.1 + 0.05 * k, 0.35, {"radius": 0.7})
			for k in 3:
				_marca(e, a, dir, reach * (k + 1) / 3.0, 0.0, 0.6 + 0.06 * k, 0.9, 0.6, {"knockback": 4.0})
		&"punzadas": # tres pinchazos cortos, cada uno un poco más allá
			for k in 3:
				_marca(e, a, dir, reach * (0.4 + 0.25 * k), randf_range(-0.3, 0.3), 0.1 + 0.15 * k, 0.5, 0.45)
		&"retraso": # pega donde estabas hace un segundo, y otra vez donde estabas medio segundo después
			C._area(e, a, C._ahora(e, a, locked), 1.0, 0.9, {"radius": 1.3})
			V._later(e, 0.5, func() -> void: C._area(e, a, C._ahora(e, a, locked), 1.0, 0.6, {"radius": 1.1}))
		&"cruzada": # muerde en diagonal de un lado y en la otra diagonal del otro
			for s: float in [mano, -mano]:
				for k in 4:
					_marca(e, a, dir, reach * (k + 1) / 4.0, s * (1.2 - 0.8 * k), 0.12 + 0.06 * k + (0.0 if s == mano else 0.3), 0.55, 0.45)
		&"astas": # barre con las astas de un lado al otro, y vuelve más cerca
			for w in 2:
				for k in 7:
					var d := dir.rotated(Vector3.UP, mano * (1.0 if w == 0 else -1.0) * deg_to_rad(-70.0 + 140.0 * k / 6.0))
					C._area(e, a, e.global_position + d * reach * (0.85 - 0.3 * w), 0.15 + 0.06 * k + 0.5 * w, 0.45, {"radius": 0.8, "knockback": 3.0})
		&"latido": # tres anillos que crecen desde el cuerpo; entre anillo y anillo no pega
			for w in 3:
				var r := 1.2 + 0.8 * w
				for k in 8 + 2 * w:
					C._area(e, a, _ronda(e.global_position, TAU * k / (8.0 + 2.0 * w), r), 0.2 + 0.25 * w, 0.4, {"radius": 0.55})
		&"ventanazo": # la ventana se abre de golpe para adelante, todo a la vez
			for k in 3:
				for i in 3:
					_marca(e, a, dir, reach * (k + 1) / 3.0, (i - 1) * (0.7 + 0.5 * k), 0.35, 0.75, 0.5, {"knockback": 7.0})
		&"cintas": # tres cintas latiguean, primero la del costado
			for s in 3:
				var d := dir.rotated(Vector3.UP, mano * deg_to_rad(-20.0 + 20.0 * s))
				for k in 4:
					C._area(e, a, e.global_position + d * reach * (k + 1) / 4.0, 0.12 + 0.18 * s + 0.04 * k, 0.4, {"radius": 0.6})
		&"goterazo": # cae gorda sobre el blanco y salpica alrededor
			C._area(e, a, at, 0.6, 1.0, {"radius": 1.2})
			for k in 6:
				C._area(e, a, _ronda(at, TAU * k / 6.0, 2.0), 0.75, 0.35, {"radius": 0.6})
		&"mazazo": # la concha baja como un mazo
			_marca(e, a, dir, reach * 0.35, 0.0, 0.3, 0.6, 0.3)
			_marca(e, a, dir, reach * 0.7, 0.0, 0.5, 1.6, 1.1, {"knockback": 7.0})
		&"picotazo": # el pico sale recto y largo, casi sin aviso
			for k in 6:
				_marca(e, a, dir, reach * (k + 1) / 6.0, 0.0, 0.12 + 0.02 * k, 0.45, 0.8)
		&"tapa": # el paño tapa todo lo de adelante y se queda un rato
			for k in 3:
				for i in 2:
					_marca(e, a, dir, reach * (k + 1) / 3.0, (i - 0.5) * 1.4, 0.45, 0.8, 0.3, {"linger": 1.2, "tick": 0.6})
		&"descuelgue": # el marco cae de cara: pega el borde, adentro queda el hueco
			for k in 4:
				for s: float in [-1.0, 1.0]:
					_marca(e, a, dir, 0.6 + reach * 0.8 * k / 3.0, s * 0.9, 0.55, 0.5, 0.6)
			for s: float in [-0.3, 0.3]:
				_marca(e, a, dir, 0.6, s, 0.55, 0.5, 0.6)
				_marca(e, a, dir, 0.6 + reach * 0.8, s, 0.55, 0.5, 0.6)
		_:
			_marca(e, a, dir, reach * 0.6, 0.0, 0.3, 1.0, 0.8)

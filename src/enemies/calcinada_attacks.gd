extends RefCounted
## Los veinte golpes propios de las criaturas de la Costra Negra (Tierras Calcinadas): uno por especie, ninguno repetido.
## En data: "shape": &"calcinada", "fx": cuál. Todo sale de áreas, proyectiles y rayos que ya se ven en coop.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar, esperar y armar las áreas ya está resuelto ahí

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"caida": _caida(e, a, locked)
		&"riel": _riel(e, a, locked)
		&"colada": _colada(e, a, locked)
		&"rebote": _rebote(e, a, V._clamped(e, a, e.global_position + V._dir(e, locked) * 2.5), 4)
		&"tablero": _tablero(e, a, locked)
		&"fuelle": _fuelle(e, a, locked)
		&"polos": _polos(e, a, locked)
		&"mecha": _mecha(e, a, locked)
		&"lluvia": _lluvia(e, a, locked)
		&"tijera": _tijera(e, a, locked)
		&"aspas": _aspas(e, a, locked)
		&"huellas": _huellas(e, a, locked)
		&"refugio": _refugio(e, a)
		&"muralla": _muralla(e, a, locked)
		&"triangulo": _triangulo(e, a, locked)
		&"racimo": _racimo(e, a, locked)
		&"soplete": _soplete(e, a, locked)
		&"nube": _nube(e, a, locked)
		&"rastrillo": _rastrillo(e, a, locked)
		&"grieta": _grieta(e, a, e.global_position, V._dir(e, locked), 0)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var size := float(a.get("radius", 2.0))
	var dir := V._flat(to)
	match StringName(a.fx):
		&"riel": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 4.0, col, w)
		&"colada", &"mecha", &"soplete", &"grieta": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 1.6, col, w)
		&"muralla": return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 8.0, col, w)
		&"fuelle", &"tijera": return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, float(a.get("arc", 70.0)), col, w)
		&"aspas", &"refugio": return Telegraph.spawn(e, &"circle", e.global_position, dir, reach, 0.0, col, w)
		&"rebote": return Telegraph.spawn(e, &"circle", e.global_position, dir, size, 0.0, col, w)
		&"tablero", &"lluvia", &"triangulo": size = 4.5
		&"polos": size = 4.0
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, e.global_position + dir), dir, size, 0.0, col, w)

static func _area(e: Enemy, a: Dictionary, at: Vector3, delay: float, mult: float, extra := {}) -> void:
	var p := {"delay": delay, "damage": e.attack_damage(a) * mult}
	p.merge(extra, true)
	Hazard.spawn(e, e.combatant, at, V._props(e, a, p))

## Dónde está el blanco ahora; si se fue, donde estaba al apuntar.
static func _ahora(e: Enemy, a: Dictionary, locked: Vector3) -> Vector3:
	return V._clamped(e, a, e.target.world_position() if e.target != null else locked)

static func _lado(dir: Vector3) -> Vector3:
	return dir.cross(Vector3.UP)

## Yunquero: un yunque enorme busca al blanco desde arriba, se clava en el último lugar donde lo vio y levanta una onda.
static func _caida(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for i in 3:
		V._later(e, 0.05 + 0.25 * i, func() -> void:
			var at := _ahora(e, a, locked)
			EnemyAttacks.beam_visual(e, at + Vector3.UP * 7.0, at + Vector3.UP * 0.2, &"fuego", 0.05 + 0.04 * i)
			if i == 2:
				_yunque(e, at, 0.75)
				_area(e, a, at, 0.75, 1.0, {"knockback": 9.0})
				_area(e, a, at, 1.0, 0.35, {"radius": float(a.get("radius", 2.4)) * 1.9, "knockback": 4.0}))

## El yunque que se ve caer (en el anfitrión; el invitado ve los golpes en el suelo).
static func _yunque(e: Enemy, at: Vector3, t: float) -> void:
	var mi := MeshInstance3D.new()
	var b := PrismMesh.new()
	b.size = Vector3(1.6, 1.1, 1.0)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("6b6660")
	m.metallic = 0.8
	m.roughness = 0.5
	MaterialLibrary.relieve(m, "hierro", true)
	b.material = m
	mi.mesh = b
	mi.rotation.x = PI
	EnemyFx.root_of(e).add_child(mi)
	mi.global_position = at + Vector3.UP * 9.0
	var tw := mi.create_tween()
	tw.tween_property(mi, "global_position", at + Vector3.UP * 0.5, t).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_interval(0.5)
	tw.tween_callback(mi.queue_free)

## Vagoneta: tiende dos rieles de fuego que no dejan salir de costado y manda la carga por el medio.
static func _riel(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 13.0))
	for i in 6:
		for s: float in [-1.7, 1.7]:
			_area(e, a, e.global_position + dir * reach * (i + 1) / 6.0 + _lado(dir) * s, 0.25 + 0.05 * i, 0.35, {"radius": 0.85, "linger": 1.8, "tick": 0.6})
	for i in 2:
		V._later(e, 0.65 + 0.45 * i, func() -> void:
			EnemyProjectile.fire(e, e.combatant, e.cast_point(), dir, 15.0, e.attack_damage(a), &"fuego", {"statuses": e.attack_statuses(a), "radius": 0.6, "splash": 1.2, "life": reach / 15.0}))

## Crisolero: se vuelca y la colada corre hacia el blanco, cada vez más ancha, y queda en el suelo.
static func _colada(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var reach := float(a.get("range", 11.0))
	for i in 6:
		_area(e, a, e.global_position + dir * reach * (i + 1) / 6.0, 0.25 + 0.16 * i, 0.7, {"radius": 0.8 + 0.2 * i, "linger": 3.2, "tick": 0.7})

## Pulga: la explosión rebota; en cada salto vuelve a apuntar y no llega más lejos que un brinco.
static func _rebote(e: Enemy, a: Dictionary, at: Vector3, left: int) -> void:
	_area(e, a, at, 0.45, 0.6, {"knockback": 3.0})
	if left <= 1:
		return
	V._later(e, 0.5, func() -> void:
		var paso := V._flat(_ahora(e, a, at) - at).limit_length(4.0)
		EnemyAttacks.beam_visual(e, at + Vector3.UP * 0.3, at + paso * 0.5 + Vector3.UP * 2.0, &"fuego", 0.06)
		_rebote(e, a, at + paso, left - 1))

## Moldero: estampa un damero en el piso. Primero saltan los cuadros negros y después los blancos.
static func _tablero(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	for i in 4:
		for j in 4:
			var p := at + dir * (i - 1.5) * 2.3 + _lado(dir) * (j - 1.5) * 2.3
			_area(e, a, p, 0.7 if (i + j) % 2 == 0 else 1.6, 0.8, {"radius": 1.1})

## Fuelle: tres soplidos en cono, cada uno más lejos y más ancho; empujan más de lo que queman.
static func _fuelle(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var arc := deg_to_rad(float(a.get("arc", 70.0)))
	var reach := float(a.get("range", 9.0))
	for w in 3:
		var n := 2 + w
		for i in n:
			var d := dir.rotated(Vector3.UP, arc * ((i + 0.5) / n - 0.5))
			_area(e, a, e.global_position + d * reach * (w + 1) / 3.0, 0.2 + 0.3 * w, 0.5, {"radius": 1.3 + 0.2 * w, "knockback": 8.0})

## Imantado: planta dos polos a los costados. El rojo tira, el azul tira más, y al final se juntan de golpe por el medio.
static func _polos(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var side := _lado(V._dir(e, locked)) * 3.6
	for i in 2:
		var p := at + side * (1.0 if i == 0 else -1.0)
		_area(e, a, p, 0.45 + 0.45 * i, 0.25, {"radius": 3.8, "pull": 6.0 + 2.0 * i})
		_area(e, a, p, 1.6, 0.8, {"radius": 2.0, "knockback": 5.0})
	V._later(e, 1.35, func() -> void:
		EnemyAttacks.beam_visual(e, at + side + Vector3.UP, at - side + Vector3.UP, &"electricidad", 0.12)
		_area(e, a, at, 0.45, 1.0, {"radius": 1.6}))

## Salamandra: prende una mecha que zigzaguea hasta el blanco; donde se acaba, revienta.
static func _mecha(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var largo := V._flat(at - e.global_position)
	var side := _lado(V._dir(e, locked))
	for i in 7:
		var p := e.global_position + largo * (i + 1) / 8.0 + side * (1.3 if i % 2 == 0 else -1.3)
		_area(e, a, p, 0.15 + 0.13 * i, 0.3, {"radius": 0.75})
	_area(e, a, at, 1.35, 1.0, {"radius": float(a.get("radius", 2.8)), "knockback": 7.0})

## Buitre: sacude el costal y llueve brasa sobre toda la zona; la última cae sobre el blanco.
static func _lluvia(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	for i in 9:
		V._later(e, 0.15 * i, func() -> void:
			var p := _ahora(e, a, locked) if i == 8 else at + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * 5.0
			EnemyAttacks.beam_visual(e, p + Vector3.UP * 6.0, p + Vector3.UP * 0.2, &"fuego", 0.03)
			_area(e, a, p, 0.6, 0.6, {"linger": 0.8, "tick": 0.6}))

## Tenazón: dos hojas de fuego se cierran como la tenaza. El único lugar limpio al final es a los costados.
static func _tijera(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var arc := deg_to_rad(float(a.get("arc", 90.0)))
	var reach := float(a.get("range", 9.0))
	for k in 4:
		var abre := arc * 0.5 * (1.0 - k / 3.0)
		for s: float in ([-1.0, 1.0] if k < 3 else [0.0]):
			var d := dir.rotated(Vector3.UP, abre * s)
			for i in 4:
				_area(e, a, e.global_position + d * reach * (i + 1) / 4.0, 0.25 + 0.25 * k, 1.0 if k == 3 else 0.5, {"radius": 1.0})

## Esmeril: un brazo de chispas da la vuelta entera alrededor de la piedra. Hay que caminar con él o alejarse.
static func _aspas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var giro := 1.0 if randf() < 0.5 else -1.0
	for k in 12:
		V._later(e, 0.13 * k, func() -> void:
			var d := dir.rotated(Vector3.UP, giro * (TAU * k / 12.0 + PI * 0.5))
			for i in 3:
				_area(e, a, e.global_position + d * float(a.get("range", 6.5)) * (i + 1) / 3.0, 0.4, 0.55, {"radius": 1.0}))

## Zorro: olfatea el rastro. Cada lugar que el blanco pisa mientras tanto prende un rato después.
static func _huellas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for i in 6:
		V._later(e, 0.28 * i, func() -> void:
			_area(e, a, _ahora(e, a, locked), 0.8, 0.55, {"linger": 1.2, "tick": 0.6}))

## Tortuga: revienta todo alrededor menos lo que está pegado al caparazón. Para salvarse hay que acercarse.
static func _refugio(e: Enemy, a: Dictionary) -> void:
	var reach := float(a.get("range", 9.0))
	for ring in 2:
		var n := 8 + 5 * ring
		for i in n:
			var d := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 0.5 * ring) / n)
			_area(e, a, e.global_position + d * reach * (0.55 + 0.4 * ring), 1.1 + 0.15 * ring, 1.0, {"radius": reach * 0.2, "knockback": 5.0})

## Carbonizado: una pared de fuego avanza entera, con un solo hueco que se corre de fila en fila.
static func _muralla(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var hueco := randi() % 5
	for row in 4:
		for i in 5:
			if i != hueco:
				_area(e, a, e.global_position + dir * float(a.get("range", 10.0)) * (row + 1) / 4.0 + _lado(dir) * (i - 2) * 1.9, 0.3 + 0.35 * row, 0.7, {"radius": 1.05})
		hueco = clampi(hueco + (1 if randf() < 0.5 else -1), 0, 4)

## Araña: clava tres clavos de vía alrededor del blanco y tensa alambre al rojo entre ellos.
static func _triangulo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	var puntas: Array[Vector3] = []
	for i in 3:
		puntas.append(at + Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / 3.0) * 3.8)
		_area(e, a, puntas[i], 0.4, 0.8, {"radius": 1.0})
	V._later(e, 0.55, func() -> void:
		for i in 3:
			var p := puntas[i]
			var q := puntas[(i + 1) % 3]
			EnemyAttacks.beam_visual(e, p + Vector3.UP * 0.8, q + Vector3.UP * 0.8, &"fuego", 0.05)
			for k in 3:
				_area(e, a, p.lerp(q, (k + 1) / 4.0), 0.5, 0.5, {"radius": 0.9, "linger": 1.6, "tick": 0.5})
		_area(e, a, at, 1.3, 1.0, {"radius": 1.5}))

## Medusa: suelta una gota que se parte en tres, y cada una en dos, siempre hacia afuera.
static func _racimo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var turn := randf() * TAU
	_area(e, a, at, 0.5, 1.0)
	for i in 3:
		var d := Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / 3.0)
		_area(e, a, at + d * 2.7, 0.95, 0.7, {"radius": 1.35})
		for s: float in [-0.5, 0.5]:
			_area(e, a, at + d * 2.7 + d.rotated(Vector3.UP, s) * 2.4, 1.4, 0.5, {"radius": 1.0})

## Cigarra: un dardo azul que no se apaga y dobla despacio hacia el blanco. Corriendo de costado no alcanza.
static func _soplete(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var rumbo := {"dir": V._dir(e, locked)} # en un diccionario para que cada vuelta siga desde la anterior
	var reach := float(a.get("range", 10.0))
	for k in 8:
		V._later(e, 0.05 + 0.24 * k, func() -> void:
			var d: Vector3 = rumbo.dir
			var giro := d.signed_angle_to(V._dir(e, _ahora(e, a, locked)), Vector3.UP)
			d = d.rotated(Vector3.UP, clampf(giro, -0.22, 0.22))
			rumbo.dir = d
			EnemyAttacks.beam_visual(e, e.cast_point(), e.global_position + d * reach + Vector3.UP * 0.5, &"electricidad", 0.07)
			for i in 4:
				_area(e, a, e.global_position + d * reach * (i + 1) / 4.0, 0.18, 0.3, {"radius": 0.85}))

## Novia: suelta una nube de hollín que gatea atrás del blanco, más lenta que un paso.
static func _nube(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var nube := {"at": V._clamped(e, a, e.global_position + V._dir(e, locked) * 3.0)}
	for k in 12:
		V._later(e, 0.4 * k, func() -> void:
			_area(e, a, nube.at, 0.25, 0.3, {"linger": 0.4, "tick": 0.3})
			nube.at += V._flat(_ahora(e, a, locked) - nube.at).limit_length(1.0))

## Ciempiés: tres surcos nacen a espaldas del blanco y vuelven rastrillando hacia el bicho; el del medio arrastra.
static func _rastrillo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lejos := V._flat(V._clamped(e, a, locked) - e.global_position).length() + 4.0
	for i in 6:
		for s in 3:
			var p := e.global_position + dir * lejos * (1.0 - i / 6.0) + _lado(dir) * (s - 1) * 2.4
			_area(e, a, p, 0.35 + 0.15 * i, 0.5, {"radius": 0.95, "pull": 5.0} if s == 1 else {"radius": 0.95})

## Topo: abre una grieta que se bifurca dos veces: una boca, dos, cuatro.
static func _grieta(e: Enemy, a: Dictionary, from: Vector3, dir: Vector3, hondo: int) -> void:
	var tramo := float(a.get("range", 11.0)) / 3.0
	for i in 2:
		_area(e, a, from + dir * tramo * (i + 1) / 2.0, 0.25 + 0.3 * hondo + 0.12 * i, 0.8, {"radius": 1.15 - 0.1 * hondo, "knockback": 3.0})
	if hondo < 2:
		for s: float in [-1.0, 1.0]:
			_grieta(e, a, from + dir * tramo, dir.rotated(Vector3.UP, s * deg_to_rad(26.0)), hondo + 1)

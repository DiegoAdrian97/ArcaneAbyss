extends RefCounted
## Los cuarenta golpes del Teatro de las Sombras (Ciudad de las Agujas): dos por especie, uno de cerca que sale del cuerpo y
## uno grande que es un cuadro de luces, ninguno repetido. En data: "shape": &"foco", "fx": cuál.
## La regla de la sala: el foco rojo quema a quien queda en la luz; en el violeta se salva el que pisa la luz verde o sale.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco
const LUZ := Color("ff5a32")
const SOMBRA := Color("8d35db")
const VERDE := Color("62fabb")
const MARFIL := Color("fff0c0") ## lo que se muestra y no lastima
const ALTO := 2.35 ## de qué altura para arriba ya no alcanza un foco

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"pasarela": _pasarela(e, a, locked)
		&"vuelto": _vuelto(e, a, locked)
		&"fuga": _fuga(e, a, locked)
		&"contrapeso": _contrapeso(e, a, locked)
		&"varillas": _varillas(e, a, locked)
		&"foso_gemelo": _foso_gemelo(e, a, locked)
		&"dueto": _dueto(e, a, locked)
		&"doble": _doble(e, a, locked)
		&"acto_omitido": _acto_omitido(e, a, locked)
		&"cara_prestada": _cara_prestada(e, a, locked)
		&"aumento": _aumento(e, a, locked)
		&"bis_de_nudos": _bis_de_nudos(e, a, locked)
		&"ropero": _ropero(e, a, locked)
		&"fila_cero": _fila_cero(e, a, locked)
		&"mutis": _mutis(e, a, locked)
		&"figurines": _figurines(e, a, locked)
		&"telon": _telon(e, a, locked)
		&"compas_impar": _compas_impar(e, a, locked)
		&"quinta_oculta": _quinta_oculta(e, a, locked)
		&"ovacion": _ovacion(e, a, locked)
		_: _de_cerca(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var dir := V._flat(to)
	var hacia := dir.normalized()
	var lado := C._lado(hacia)
	var base := e.global_position
	var at := V._clamped(e, a, base + dir)
	match StringName(a.fx):
		# Los grandes: el pedazo de escenario que se va a iluminar.
		&"pasarela": return Telegraph.spawn(e, &"circle", (base + at) * 0.5, dir, V._flat(at - base).length() * 0.5 + 2.6, 0.0, col, w)
		&"vuelto": return Telegraph.spawn(e, &"line", base, dir, V._flat(at - base).length() * 1.25, 5.0, col, w)
		&"fuga": return Telegraph.spawn(e, &"line", at - lado * 4.4, lado, 8.8, 6.4, col, w)
		&"contrapeso": return Telegraph.spawn(e, &"circle", at, dir, 2.9, 0.0, col, w)
		&"varillas": return Telegraph.spawn(e, &"cone", base, dir, reach, 126.0, col, w)
		&"foso_gemelo": return Telegraph.spawn(e, &"line", at - hacia * 1.3, dir, 2.6, 2.6, col, w)
		&"dueto": return Telegraph.spawn(e, &"line", at - hacia * 4.6, dir, 9.2, 4.5, col, w)
		&"doble": return Telegraph.spawn(e, &"circle", at, dir, 1.1, 0.0, col, w)
		&"acto_omitido": return Telegraph.spawn(e, &"circle", at, dir, 4.6, 0.0, col, w)
		&"cara_prestada": return Telegraph.spawn(e, &"circle", at, dir, 5.0, 0.0, col, w)
		&"aumento": return Telegraph.spawn(e, &"circle", base + hacia * 1.5, dir, 3.4, 0.0, col, w)
		&"bis_de_nudos": return Telegraph.spawn(e, &"circle", at, dir, 2.6, 0.0, col, w)
		&"ropero": return Telegraph.spawn(e, &"circle", at, dir, 3.8, 0.0, col, w)
		&"fila_cero": return Telegraph.spawn(e, &"circle", at, dir, 4.5, 0.0, col, w)
		&"mutis": return Telegraph.spawn(e, &"circle", at, dir, 6.0, 0.0, col, w)
		&"figurines": return Telegraph.spawn(e, &"circle", at, dir, 3.4, 0.0, col, w)
		&"telon": return Telegraph.spawn(e, &"line", at - lado * 5.0, lado, 10.0, 1.1, col, w)
		&"compas_impar": return Telegraph.spawn(e, &"circle", base, dir, 7.2, 0.0, col, w)
		&"quinta_oculta": return Telegraph.spawn(e, &"line", base, dir, reach, 7.0, col, w)
		&"ovacion": return Telegraph.spawn(e, &"line", at - lado * 3.5, lado, 7.0, 1.8, col, w)
		# Los de cerca: la forma del miembro que pega.
		&"guino": return Telegraph.spawn(e, &"cone", base, dir, reach, 44.0, col, w)
		&"cambio": return Telegraph.spawn(e, &"line", base, dir, reach, 3.4, col, w)
		&"picoteo": return Telegraph.spawn(e, &"line", base, dir, reach + 0.6, 1.3, col, w)
		&"pendulo": return Telegraph.spawn(e, &"cone", base, dir, reach + 0.6, 130.0, col, w)
		&"abanicazo": return Telegraph.spawn(e, &"cone", base, dir, reach * 0.75, 140.0, col, w)
		&"tabla": return Telegraph.spawn(e, &"line", base + hacia * 0.5, dir, 3.4, 1.9, col, w)
		&"barro": return Telegraph.spawn(e, &"cone", base, dir, reach + 1.0, 42.0, col, w)
		&"paso_trocado": return Telegraph.spawn(e, &"circle", base, dir, 2.5, 0.0, col, w)
		&"pie_de_pagina": return Telegraph.spawn(e, &"line", at - lado * 2.6, lado, 5.2, 0.8, col, w)
		&"hollin": return Telegraph.spawn(e, &"cone", base, dir, reach, 84.0, col, w)
		&"lente": return Telegraph.spawn(e, &"circle", at, dir, 1.75, 0.0, col, w)
		&"lazada": return Telegraph.spawn(e, &"circle", at, dir, 1.05, 0.0, col, w)
		&"gancho": return Telegraph.spawn(e, &"line", base + hacia * (reach + 1.4), -dir, reach + 1.0, 1.4, col, w)
		&"butaca": return Telegraph.spawn(e, &"line", base + hacia * 0.2, dir, 3.2, 3.0, col, w)
		&"reverencia": return Telegraph.spawn(e, &"cone", base, dir, reach, 30.0, col, w)
		&"talle": return Telegraph.spawn(e, &"line", at - lado * 2.2, lado, 4.4, 0.7, col, w)
		&"tirante": return Telegraph.spawn(e, &"line", base, dir, reach + 0.6, 0.7, col, w)
		&"redoble": return Telegraph.spawn(e, &"cone", base, dir, reach, 178.0, col, w)
		&"pizzicato": return Telegraph.spawn(e, &"cone", base, dir, reach, 74.0, col, w)
		&"palma": return Telegraph.spawn(e, &"line", base + hacia * 0.5, dir, 2.6, 4.8, col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.5, 0.0, col, w)


# --- La parrilla de luces ---

static func _en_disco(p: Vector3, at: Vector3, r: float) -> bool:
	return V._flat(p - at).length() <= r and absf(p.y - at.y) <= ALTO

static func _en_haz(p: Vector3, centro: Vector3, dir: Vector3, r: float, angulo: float) -> bool:
	var plano := V._flat(p - centro)
	return _en_disco(p, centro, r) and (plano.length() < 0.3 or rad_to_deg(dir.angle_to(plano)) <= angulo * 0.5)

static func _en_tira(p: Vector3, desde: Vector3, dir: Vector3, largo: float, ancho: float) -> bool:
	var d := p - desde
	return d.dot(dir) >= 0.0 and d.dot(dir) <= largo and absf(d.dot(C._lado(dir))) <= ancho * 0.5 and absf(d.y) <= ALTO

## Le pega a cada uno que esté donde dice `donde`, que recibe el lugar y contesta sí o no.
static func _golpea(e: Enemy, a: Dictionary, mult: float, donde: Callable) -> void:
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		if donde.call(c.world_position()):
			EnemyAttacks.strike(e, a, c, mult)

## Un foco redondo que se prende a los `espera` segundos: pega adentro.
static func _luz(e: Enemy, a: Dictionary, at: Vector3, r: float, espera: float, mult: float) -> void:
	Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, r, 0.0, LUZ, espera, true)
	V._later(e, espera, func() -> void:
		EnemyAttacks.beam_visual(e, at + Vector3.UP * 4.0, at, &"fuego", minf(r * 0.12, 0.25))
		EnemyFx.burst(e, at + Vector3.UP * 0.2, LUZ, 10, 3.0)
		_golpea(e, a, mult, func(p: Vector3) -> bool: return _en_disco(p, at, r)))

## Un haz que sale de `centro` abierto `angulo` grados.
static func _haz(e: Enemy, a: Dictionary, centro: Vector3, dir: Vector3, r: float, angulo: float, espera: float, mult: float) -> void:
	Telegraph.spawn(e, &"cone", centro, dir, r, angulo, LUZ, espera, true)
	V._later(e, espera, func() -> void:
		EnemyAttacks.beam_visual(e, centro + Vector3.UP * 3.0, centro + dir * r * 0.7, &"fuego", 0.11)
		_golpea(e, a, mult, func(p: Vector3) -> bool: return _en_haz(p, centro, dir, r, angulo)))

## Una tira de candilejas: sale de `desde` y mide `largo` por `ancho`. Si es `rasante`, se salta.
static func _tira(e: Enemy, a: Dictionary, desde: Vector3, dir: Vector3, largo: float, ancho: float, espera: float, mult: float, rasante := false) -> void:
	Telegraph.spawn(e, &"line", desde, dir, largo, ancho, LUZ, espera, true)
	V._later(e, espera, func() -> void:
		EnemyAttacks.beam_visual(e, desde + Vector3.UP * 0.25, desde + dir * largo + Vector3.UP * 0.25, StringName(a.element), minf(ancho * 0.12, 0.2))
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var cuerpo := c.body() as CharacterBody3D
			if rasante and cuerpo != null and not cuerpo.is_on_floor():
				continue
			if _en_tira(c.world_position(), desde, dir, largo, ancho):
				EnemyAttacks.strike(e, a, c, mult))

## Se apaga todo en `r` metros: cobra a quien siga adentro y no esté donde dice `salvo`.
static func _apagon(e: Enemy, a: Dictionary, centro: Vector3, r: float, espera: float, mult: float, salvo: Callable) -> void:
	Telegraph.spawn(e, &"circle", centro, Vector3.FORWARD, r, 0.0, SOMBRA, espera, true)
	V._later(e, espera, func() -> void:
		for k in 6:
			EnemyFx.burst(e, _ronda(centro, TAU * k / 6.0, r * 0.7) + Vector3.UP * 0.3, SOMBRA, 8, 3.0)
		_golpea(e, a, mult, func(p: Vector3) -> bool: return _en_disco(p, centro, r) and not salvo.call(p)))

## La luz verde: donde hay que estar cuando se apague.
static func _refugio(e: Enemy, at: Vector3, r: float, dura: float) -> void:
	Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, r, 0.0, VERDE, dura, true)
	EnemyFx.burst(e, at + Vector3.UP * 0.3, VERDE, 8, 1.6)

static func _ronda(at: Vector3, ang: float, r: float) -> Vector3:
	return at + Vector3.FORWARD.rotated(Vector3.UP, ang) * r

static func _rumbo(v: Vector3) -> float:
	return atan2(-v.x, -v.z)


# --- Los cuadros ---

## Candileja: apaga la sala y te presta una pasarela. Son cinco luces en zigzag hacia ella, y cada una dura un paso.
static func _pasarela(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var at := V._clamped(e, a, locked)
	var cerca := e.global_position + dir * 1.8
	var medio := (e.global_position + at) * 0.5
	var r := V._flat(at - e.global_position).length() * 0.5 + 2.6
	for k in 5:
		var escalon := at.lerp(cerca, k / 4.0) + C._lado(dir) * (0.9 if k % 2 == 0 else -0.9)
		V._later(e, 0.05 + 0.7 * k, func() -> void:
			_refugio(e, escalon, 1.45, 1.0)
			V._later(e, 0.3, func() -> void:
				_apagon(e, a, medio, r, 0.7, 0.45, func(p: Vector3) -> bool: return _en_disco(p, escalon, 1.5))))

## Boletero: echa a rodar dos monedas que se abren, se cruzan justo en el blanco y siguen. El vuelto viene derecho y ligero.
static func _vuelto(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var base := e.global_position
	var largo := maxf(V._flat(V._clamped(e, a, locked) - base).length(), 3.0)
	for k in 9:
		var u := 1.25 * (k + 1) / 9.0
		for s: float in [-1.0, 1.0]:
			_luz(e, a, base + dir * largo * u + C._lado(dir) * s * sin(PI * u) * 2.4, 0.8, 0.3 + 0.15 * k, 0.4)
	for k in 5:
		_luz(e, a, base + dir * largo * (1.2 - 0.25 * k), 1.0, 2.05 + 0.1 * k, 0.45)

## Clave: una fuga a dos voces sobre el pentagrama. La segunda repite la melodía dos compases tarde y dos líneas más arriba.
static func _fuga(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var at := V._clamped(e, a, locked)
	for k in 5:
		Telegraph.spawn(e, &"line", at - lado * 4.4 + dir * 1.35 * (k - 2), lado, 8.8, 0.1, MARFIL, 3.2, true)
	var melodia: Array[int] = []
	for k in 5:
		melodia.append(randi() % 5)
	for voz in 2:
		for k in 5:
			var linea := (melodia[k] + 2 * voz) % 5
			var nota := at + lado * 1.75 * (k - 2) + dir * 1.35 * (linea - 2)
			V._later(e, 0.05 + 0.38 * (k + 2 * voz), func() -> void: _luz(e, a, nota, 1.05, 0.6, 0.5))

## Contrapeso: dos focos atados a la misma polea. Cuando uno baja y quema, el otro sube y deja lugar; al final bajan los dos.
static func _contrapeso(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var otro := at + C._lado(V._dir(e, locked)) * (4.4 if randf() < 0.5 else -4.4)
	EnemyAttacks.beam_visual(e, at + Vector3.UP * 4.5, otro + Vector3.UP * 4.5, &"arcano", 0.04)
	for k in 3:
		var baja := at if k % 2 == 0 else otro
		var sube := otro if k % 2 == 0 else at
		V._later(e, 0.05 + 0.85 * k, func() -> void:
			if k < 2:
				_luz(e, a, baja, 2.9, 0.85, 0.7)
				_refugio(e, sube, 1.4, 0.85)
			else:
				_luz(e, a, baja, 2.1, 0.85, 0.7)
				_luz(e, a, sube, 2.1, 0.85, 0.7))

## Dama: abre siete varillas de luz y hay que meterse en un pliegue. Después cierra el abanico desde las puntas hacia el medio.
static func _varillas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var base := e.global_position
	var largo := float(a.range)
	for k in 7:
		_tira(e, a, base, dir.rotated(Vector3.UP, deg_to_rad(20.0 * (k - 3))), largo, 0.5, 0.6, 0.6)
	for par in 2:
		for s: float in [-1.0, 1.0]:
			var tela := dir.rotated(Vector3.UP, deg_to_rad(s * (50.0 - 26.0 * par)))
			V._later(e, 0.65 + 0.5 * par, func() -> void: _haz(e, a, base, tela, largo, 26.0, 0.6, 0.7))
	V._later(e, 1.65, func() -> void: _haz(e, a, base, dir, largo, 22.0, 0.6, 1.0))

## Escotilla: abre un foso en tus pies y copia el paso con que lo esquivaste: el gemelo se abre adonde seguías yendo. Dos veces.
static func _foso_gemelo(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var estuvo := {"at": V._clamped(e, a, locked)}
	_tira(e, a, V._clamped(e, a, locked) - dir * 1.3, dir, 2.6, 2.6, 0.7, 0.9)
	for k in 2:
		V._later(e, 0.55 + 0.8 * k, func() -> void:
			var ahora := C._ahora(e, a, locked)
			var antes: Vector3 = estuvo.at
			var paso := V._flat(ahora - antes).limit_length(2.6)
			estuvo.at = ahora
			_tira(e, a, ahora + paso - dir * 1.3, dir, 2.6, 2.6, 0.75, 0.8))

## Fagot: toca de este lado y el caño le contesta del otro. Las dos notas vienen por veredas distintas y se encuentran en el medio.
static func _dueto(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var at := V._clamped(e, a, locked)
	for k in 4:
		var lejos := 4.0 - 1.15 * k
		_luz(e, a, at - dir * lejos + lado * 1.15, 1.1, 0.4 + 0.42 * k, 0.5)
		_luz(e, a, at + dir * lejos - lado * 1.15, 1.1, 0.61 + 0.42 * k, 0.5)
	V._later(e, 1.75, func() -> void: _luz(e, a, at, 2.7, 0.7, 0.95))

## Farándula: ensaya tus pasos un compás y medio y después los baila con luz, uno por uno. No vuelvas por donde viniste.
static func _doble(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 8:
		V._later(e, 0.05 + 0.2 * k, func() -> void:
			var huella := C._ahora(e, a, locked)
			Telegraph.spawn(e, &"circle", huella, Vector3.FORWARD, 0.4, 0.0, MARFIL, 1.5, true)
			V._later(e, 1.35, func() -> void: _luz(e, a, huella, 1.25, 0.45, 0.45)))

## Libreto: pasa las páginas de tres actos y se saltea uno. Los hace en el mismo orden; cuando apaga, vale el que no leyó.
static func _acto_omitido(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked))
	var actos := [0, 1, 2, 3]
	actos.shuffle()
	for k in 3:
		var telon := Vector3.FORWARD.rotated(Vector3.UP, desde + TAU * (int(actos[k]) + 0.5) / 4.0)
		V._later(e, 0.05 + 0.3 * k, func() -> void: Telegraph.spawn(e, &"cone", at, telon, 4.6, 86.0, MARFIL, 0.28, true))
		V._later(e, 1.0 + 0.42 * k, func() -> void: _haz(e, a, at, telon, 4.6, 88.0, 0.42, 0.6))
	var omitido := Vector3.FORWARD.rotated(Vector3.UP, desde + TAU * (int(actos[3]) + 0.5) / 4.0)
	V._later(e, 2.35, func() -> void:
		_apagon(e, a, at, 4.6, 0.8, 1.0, func(p: Vector3) -> bool: return _en_haz(p, at, omitido, 4.6, 92.0)))

## Máscara: se pone tu cara y hace de espejo. El foco cae siempre en tu opuesto y deja humo, así que uno mismo se cierra el paso.
static func _cara_prestada(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	_refugio(e, at, 5.0, 3.0)
	for k in 6:
		V._later(e, 0.05 + 0.42 * k, func() -> void:
			var reflejo := at - V._flat(C._ahora(e, a, locked) - at)
			_luz(e, a, reflejo, 1.5, 0.5, 0.6)
			C._area(e, a, reflejo, 0.5, 0.12, {"radius": 1.1, "linger": 1.5, "tick": 0.5, "knockback": 0.0}))
	for k in 2:
		V._later(e, 0.6 + 1.2 * k, func() -> void:
			_apagon(e, a, at, 8.0, 0.8, 0.5, func(p: Vector3) -> bool: return _en_disco(p, at, 5.0)))

## Monóculo: la lente te persigue mientras se achica. Cuando la luz cabe en una moneda, quema.
static func _aumento(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var lente := {"at": e.global_position + V._dir(e, locked) * 1.5}
	for k in 11:
		V._later(e, 0.05 + 0.19 * k, func() -> void:
			var en: Vector3 = lente.at
			en += V._flat(C._ahora(e, a, locked) - en).limit_length(0.9)
			lente.at = en
			EnemyAttacks.beam_visual(e, e.cast_point(), en + Vector3.UP * 0.1, &"fuego", 0.02 + 0.005 * k)
			if k < 10:
				Telegraph.spawn(e, &"circle", en, Vector3.FORWARD, lerpf(3.4, 1.3, k / 9.0), 0.0, MARFIL if k < 6 else LUZ, 0.2, true)
			else:
				_luz(e, a, en, 1.45, 0.4, 1.3)
				C._area(e, a, en, 0.4, 0.12, {"radius": 1.2, "linger": 1.6, "tick": 0.5, "knockback": 0.0}))

## Nudo: hay que contar los aplausos. Con uno se desata y conviene quedarse adentro del lazo; con dos se cierra y hay que salir.
static func _bis_de_nudos(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 3:
		var aplausos := 1 + randi() % 2
		V._later(e, 0.05 + 1.15 * k, func() -> void:
			var at := C._ahora(e, a, locked)
			for j in aplausos:
				V._later(e, 0.01 + 0.2 * j, func() -> void: EnemyFx.burst(e, e.cast_point(), MARFIL, 26, 6.0))
			if aplausos == 1:
				_refugio(e, at, 1.7, 0.95)
				_apagon(e, a, at, 5.5, 0.95, 0.65, func(p: Vector3) -> bool: return _en_disco(p, at, 1.8))
			else:
				_luz(e, a, at, 2.7, 0.95, 0.65))

## Percha: cuelga cinco abrigos de luz alrededor y los hace girar a saltos. El lugar que acaba de quemar es el que queda libre.
static func _ropero(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var desde := randf() * TAU
	for k in 6:
		V._later(e, 0.05 + 0.44 * k, func() -> void:
			for j in 5:
				_luz(e, a, _ronda(at, desde + TAU * (j + 0.5 * k) / 5.0, 2.6), 1.25, 0.44, 0.45))
	_luz(e, a, at, 1.5, 0.95, 0.5)
	_luz(e, a, at, 1.5, 2.7, 0.7)

## Platea: pide silencio. Mientras la luz es violeta muerde al que se mueve; después cierra la fila entera, y ahí sí hay que saltar.
static func _fila_cero(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var lado := C._lado(V._dir(e, locked))
	Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, 4.5, 0.0, VERDE, 0.95, true)
	V._later(e, 0.95, func() -> void:
		var sentados := {}
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			sentados[c.uid] = c.world_position()
		Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, 4.5, 0.0, SOMBRA, 0.45, true)
		V._later(e, 0.45, func() -> void:
			for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
				var hoy := c.world_position()
				if sentados.has(c.uid) and _en_disco(hoy, at, 4.5) and V._flat(hoy - Vector3(sentados[c.uid])).length() > 0.5:
					EnemyFx.burst(e, hoy + Vector3.UP * 0.4, SOMBRA, 20, 4.0)
					EnemyAttacks.strike(e, a, c, 0.75)))
	V._later(e, 1.45, func() -> void: _tira(e, a, C._ahora(e, a, locked) - lado * 5.0, lado, 10.0, 1.8, 0.75, 1.0, true))

## Primera sombra: la salida de escena en tres pasos. Al bastidor, afuera del bastidor, y por último a los pies de ella, a saludar.
static func _mutis(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var lado := C._lado(V._dir(e, locked))
	_refugio(e, at + lado * 3.4, 1.5, 1.3)
	_refugio(e, at - lado * 3.4, 1.5, 1.3)
	_apagon(e, a, at, 6.0, 1.3, 0.8, func(p: Vector3) -> bool: return _en_disco(p, at + lado * 3.4, 1.6) or _en_disco(p, at - lado * 3.4, 1.6))
	V._later(e, 1.35, func() -> void: _luz(e, a, C._ahora(e, a, locked), 2.7, 0.75, 0.8))
	V._later(e, 2.15, func() -> void:
		var pies := e.global_position
		_refugio(e, pies, 2.8, 1.5)
		_apagon(e, a, pies, 9.5, 1.5, 1.1, func(p: Vector3) -> bool: return _en_disco(p, pies, 2.9)))

## Sastre: clava tres figurines y los une con alambre, lado por lado. Se sale por el que ya pinchó, antes de que llene el molde.
static func _figurines(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var desde := _rumbo(V._dir(e, locked)) + PI
	var puntas: Array[Vector3] = []
	for k in 3:
		puntas.append(_ronda(at, desde + TAU * k / 3.0, 3.5))
		EnemyAttacks.beam_visual(e, puntas[k], puntas[k] + Vector3.UP * 1.8, &"arcano", 0.07)
	for k in 3:
		var filo := puntas[(k + 1) % 3] - puntas[k]
		_tira(e, a, puntas[k], filo.normalized(), filo.length(), 0.8, 0.55 + 0.4 * k, 0.55)
	V._later(e, 1.4, func() -> void:
		Telegraph.spawn(e, &"cone", puntas[0], (at - puntas[0]).normalized(), 5.6, 60.0, LUZ, 0.95, true)
		V._later(e, 0.95, func() -> void:
			EnemyFx.burst(e, at + Vector3.UP * 0.4, LUZ, 30, 5.0)
			_golpea(e, a, 1.1, func(p: Vector3) -> bool:
				var adentro := absf(p.y - at.y) <= ALTO
				for k in 3:
					var medio := (puntas[k] + puntas[(k + 1) % 3]) * 0.5
					adentro = adentro and (p - medio).dot(at - medio) >= 0.0
				return adentro)))

## Telonero: baja el telón encima tuyo y parte la sala. Un lado queda a oscuras y el otro a pleno; la tela no se vuelve a cruzar.
static func _telon(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked) * (1.0 if randf() < 0.5 else -1.0)
	var lado := C._lado(dir)
	var punta := V._clamped(e, a, locked) - lado * 5.0
	Telegraph.spawn(e, &"line", punta + dir * 2.8, lado, 10.0, 4.4, VERDE, 2.0, true)
	for k in 3:
		V._later(e, 0.05 + 0.28 * k, func() -> void:
			EnemyAttacks.beam_visual(e, punta + Vector3.UP * (4.5 - 1.5 * k), punta + lado * 10.0 + Vector3.UP * (4.5 - 1.5 * k), &"oscuridad", 0.12))
	_tira(e, a, punta, lado, 10.0, 1.2, 0.95, 0.9)
	for k in 6:
		C._area(e, a, punta + lado * (1.0 + 1.6 * k), 1.0, 0.3, {"radius": 0.85, "linger": 1.5, "tick": 0.7, "knockback": 0.0})
	_tira(e, a, punta - dir * 2.8, lado, 10.0, 4.4, 2.0, 0.9)

## Timbal: el parche vibra por aros, unos sí y otros no, y en cada golpe se dan vuelta. Son cinco tiempos y el cuarto llega tarde.
static func _compas_impar(e: Enemy, a: Dictionary, _locked: Vector3) -> void:
	var base := e.global_position
	var tiempos := [0.5, 1.0, 1.5, 2.35, 2.7]
	for k in 5:
		var golpe: float = tiempos[k]
		V._later(e, golpe - 0.42, func() -> void:
			for j in 4:
				var suena := (j + k) % 2 == 1
				Telegraph.spawn(e, &"circle", base, Vector3.FORWARD, 7.2 - 1.8 * j, 0.0, LUZ if suena else VERDE, 0.42, true)
			V._later(e, 0.42, func() -> void:
				EnemyFx.burst(e, base + Vector3.UP * 0.6, LUZ, 24, 7.0)
				_golpea(e, a, 0.55, func(p: Vector3) -> bool:
					return _en_disco(p, base, 7.2) and (int((7.2 - V._flat(p - base).length()) / 1.8) + k) % 2 == 1)))

## Tramoya: cuatro cuerdas a la vista, que puntea salteadas. La quinta no estaba dibujada: pasa justo por donde te escondiste.
static func _quinta_oculta(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var base := e.global_position
	var largo := float(a.range)
	var orden := [-1.5, -0.5, 0.5, 1.5]
	orden.shuffle()
	for k in 4:
		var cuerda := base + lado * 2.1 * float(orden[k])
		Telegraph.spawn(e, &"line", cuerda, dir, largo, 0.12, MARFIL, 1.9, true)
		V._later(e, 0.1 + 0.32 * k, func() -> void: _tira(e, a, cuerda, dir, largo, 1.05, 0.5, 0.6))
	V._later(e, 1.75, func() -> void:
		var oculta := V._dir(e, C._ahora(e, a, locked))
		_tira(e, a, e.global_position, oculta, largo, 1.6, 0.6, 1.1))

## Aplauso: palma de los costados, palma de adelante y atrás, y a la tercera se arrepiente: chocan las manos donde nadie miraba.
static func _ovacion(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	for k in 3:
		var eje := C._lado(dir) if k % 2 == 0 else dir
		V._later(e, 0.05 + 0.8 * k, func() -> void:
			var at := C._ahora(e, a, locked)
			if k < 2:
				for s: float in [-1.0, 1.0]:
					Telegraph.spawn(e, &"line", at + eje * s * 3.4, -eje * s, 2.0, 1.4, MARFIL, 0.6, true)
				_luz(e, a, at, 1.7, 0.6, 0.65)
			else:
				Telegraph.spawn(e, &"circle", at, dir, 1.4, 0.0, VERDE, 0.75, true)
				for s: float in [-1.0, 1.0]:
					_luz(e, a, at + eje * s * 3.0, 1.55, 0.75, 1.0)
					_luz(e, a, at + C._lado(eje) * s * 3.0, 1.55, 0.75, 1.0))


# --- De cerca ---

static func _de_cerca(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := V._dir(e, locked)
	var lado := C._lado(dir)
	var base := e.global_position
	var at := V._clamped(e, a, locked)
	var reach := float(a.get("range", 3.0))
	match StringName(a.fx):
		&"guino": # guiña dos veces, y cuando parece que se apagó abre el ojo del todo
			_haz(e, a, base, dir, reach, 44.0, 0.08, 0.35)
			_haz(e, a, base, dir, reach, 44.0, 0.32, 0.35)
			V._later(e, 0.55, func() -> void: _haz(e, a, base, dir, reach, 78.0, 0.4, 0.75))
		&"cambio": # pica el boleto con la derecha y, mientras mirás esa mano, sella con la izquierda
			C._area(e, a, base + dir * 1.5 + lado * 0.9, 0.08, 0.5, {"radius": 0.7})
			C._area(e, a, base + dir * 2.1 - lado * 0.7, 0.5, 0.9, {"radius": 1.15})
		&"picoteo": # tres picotazos fuera de tiempo: el lejano, un silencio, y los dos de cerca pegados
			for k in 3:
				C._area(e, a, base + dir * reach * [1.0, 0.4, 0.72][k], [0.06, 0.52, 0.68][k], 0.5, {"radius": 0.65})
		&"pendulo": # la bolsa cruza de izquierda a derecha y vuelve el doble de rápido
			for k in 10:
				var va := k if k < 5 else 9 - k
				var cuelga := dir.rotated(Vector3.UP, deg_to_rad(52.0 - 26.0 * va))
				C._area(e, a, base + cuelga * reach * 0.85, 0.06 + (0.1 * k if k < 5 else 0.35 + 0.055 * k), 0.3, {"radius": 0.7})
		&"abanicazo": # cerrado, un golpecito en la nariz; abierto, la cachetada
			_tira(e, a, base, dir, reach, 0.5, 0.06, 0.45)
			V._later(e, 0.15, func() -> void: _haz(e, a, base, dir, reach * 0.75, 140.0, 0.4, 0.75))
		&"tabla": # el tablón salta bajo los pies y la tapa cae un paso más allá
			_tira(e, a, base + dir * 0.5, dir, 1.5, 1.9, 0.06, 0.55)
			_tira(e, a, base + dir * 2.1, dir, 1.8, 1.9, 0.55, 0.85)
		&"barro": # la nota sale finita y se va hinchando; donde revienta queda el charco
			for k in 3:
				C._area(e, a, base + dir * (0.9 + 1.2 * k), 0.06 + 0.24 * k, 0.45, {"radius": 0.55 + 0.35 * k, "linger": 1.6 if k == 2 else 0.0, "tick": 0.7})
		&"paso_trocado": # el cuadrado del vals: adelante, al costado, atrás, y cierra con los pies juntos
			for k in 4:
				C._area(e, a, _ronda(base, _rumbo(dir) + deg_to_rad(45.0 - 90.0 * k), 1.6), 0.06 + 0.2 * k, 0.55, {"radius": 0.95})
			C._area(e, a, base + dir * 1.3, 0.95, 0.6, {"radius": 1.0})
		&"pie_de_pagina": # una raya al ras, que se salta, y la llamada: un asterisco justo ahí
			_tira(e, a, at - lado * 2.6, lado, 5.2, 0.8, 0.08, 0.6, true)
			for k in 3:
				var trazo := dir.rotated(Vector3.UP, PI * k / 3.0)
				_tira(e, a, at - trazo * 1.7, trazo, 3.4, 0.45, 0.6 + 0.08 * k, 0.45)
		&"hollin": # aspira hondo y después suelta lo que tenía en los pulmones
			C._area(e, a, base + dir * 0.6, 0.12, 0.1, {"radius": reach, "pull": 6.0, "knockback": 0.0})
			V._later(e, 0.25, func() -> void: _haz(e, a, base, dir, reach, 84.0, 0.4, 0.8))
			C._area(e, a, base + dir * 1.8, 0.7, 0.15, {"radius": 1.3, "linger": 1.8, "tick": 0.6, "knockback": 0.0})
		&"lente": # el aro de bronce aplasta el borde; un instante después quema el centro
			EnemyFx.burst(e, at + Vector3.UP * 0.2, LUZ, 16, 4.0)
			_golpea(e, a, 0.7, func(p: Vector3) -> bool: return _en_disco(p, at, 1.75) and not _en_disco(p, at, 0.8))
			_luz(e, a, at, 0.9, 0.55, 0.9)
		&"lazada": # tira el lazo y espera a que lo pises; el cabo suelto castiga a quien se fue por atrás
			_tira(e, a, base, -dir, reach, 0.8, 0.2, 0.55)
			_luz(e, a, at, 1.05, 0.5, 0.95)
			C._area(e, a, at, 0.55, 0.05, {"radius": 1.05, "pull": 5.0, "knockback": 0.0})
		&"gancho": # pasa de largo y engancha desde la espalda hacia ella
			for k in 4:
				C._area(e, a, base + dir * (reach + 0.8 - 0.85 * k), 0.06 + 0.11 * k, 0.4, {"radius": 0.72, "pull": 4.0, "knockback": 0.0})
		&"butaca": # se cierra por fuera: primero los bordes, después más adentro, y al final la dentellada
			for k in 2:
				for x: float in [0.4 + 0.6 * k, 2.8 - 0.6 * k]:
					_tira(e, a, base + dir * x - lado * 1.5, lado, 3.0, 0.6, 0.08 + 0.26 * k, 0.45)
			_tira(e, a, base + dir * 1.6 - lado * 1.5, lado, 3.0, 0.9, 0.66, 0.95)
		&"reverencia": # se inclina y su sombra llega primero; al enderezarse la recoge de golpe
			_haz(e, a, base, dir, reach, 30.0, 0.06, 0.8)
			_apagon(e, a, base, 2.6, 0.7, 0.7, func(p: Vector3) -> bool: return _en_haz(p, base, dir, 2.6, 60.0))
		&"talle": # hombros, largo y cintura: toma tres medidas sobre el mismo cliente
			_tira(e, a, at - lado * 2.2, lado, 4.4, 0.7, 0.06, 0.5)
			_tira(e, a, base, dir, reach + 0.8, 0.7, 0.36, 0.5)
			_luz(e, a, at, 1.0, 0.75, 0.6)
		&"tirante": # el cuerazo duele en la punta; pegado al telonero apenas roza. Y chasquea otra vez donde estés
			_tira(e, a, base, dir, reach, 0.7, 0.06, 0.3)
			C._area(e, a, base + dir * reach, 0.1, 0.8, {"radius": 0.8})
			V._later(e, 0.3, func() -> void:
				var otra := V._dir(e, C._ahora(e, a, locked))
				C._area(e, a, base + otra * reach, 0.4, 0.7, {"radius": 0.8}))
		&"redoble": # palillo y palillo a cada costado, silencio, y el golpe que no suena
			for k in 6:
				var palo := dir.rotated(Vector3.UP, deg_to_rad(45.0 if k % 2 == 0 else -45.0))
				_haz(e, a, base, palo, reach, 88.0, 0.06 + 0.1 * k, 0.16)
			V._later(e, 0.75, func() -> void: _luz(e, a, base, reach, 0.6, 0.8))
		&"pizzicato": # puntea a ciegas por donde le parece, y la última la afina
			for k in 4:
				var tanteo := dir.rotated(Vector3.UP, deg_to_rad(randf_range(-32.0, 32.0)))
				C._area(e, a, base + tanteo * randf_range(1.2, reach), 0.08 + 0.15 * k, 0.4, {"radius": 0.55})
			V._later(e, 0.55, func() -> void: C._area(e, a, C._ahora(e, a, locked), 0.35, 0.75, {"radius": 0.75}))
		&"palma": # una palma barre el piso cerca y la otra vuelve más lejos: las dos se saltan
			_tira(e, a, base + dir * 1.1 - lado * 2.4, lado, 4.8, 1.2, 0.08, 0.6, true)
			_tira(e, a, base + dir * 2.4 + lado * 2.4, -lado, 4.8, 1.3, 0.55, 0.75, true)

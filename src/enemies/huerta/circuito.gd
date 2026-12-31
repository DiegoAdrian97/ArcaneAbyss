extends RefCounted
## Los cuarenta golpes de la Huerta del Trueno (Archipiélago): dos por especie, uno de cerca que sale del cuerpo y uno grande
## que tiende un circuito entre bornes, cada uno conectado a su manera. En data: "shape": &"circuito", "fx": cuál.
## Azul es cable con corriente. Verde es tierra: ahí no pasa nada. Lo que va en serie se corta pisando un borne todavía apagado.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## armar áreas y seguir al blanco
const AZUL := Color("6fd2ff")
const VERDE := Color("8fe36a")
const HOMBRO := Vector3(0, 0.55, 0) ## a qué altura corre el cable

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := V._clamped(e, a, locked)
	var dir := V._dir(e, locked)
	match StringName(a.fx):
		&"panal": _panal(e, a, at, dir)
		&"siembra": _siembra(e, a, at, dir)
		&"comba": _comba(e, a, at, dir)
		&"cano": _cano(e, a, at, dir)
		&"escalera": _escalera(e, a, at, dir)
		&"hervor": _hervor(e, a, at, dir)
		&"cruce": _cruce(e, a, at, dir)
		&"granizo": _granizo(e, a, at, dir)
		&"compuertas": _compuertas(e, a, dir)
		&"cascara": _cascara(e, a, at, dir)
		&"ramas": _ramas(e, a, at, dir)
		&"soles": _soles(e, a, at, dir)
		&"tierra": _tierra(e, a, at, dir)
		&"caliz": _caliz(e, a, at, dir)
		&"lazo": _lazo(e, a, at, dir)
		&"estornudo": _estornudo(e, a, at, dir)
		&"miradas": _miradas(e, a, at)
		&"goteo": _goteo(e, a, at)
		&"torbellino": _torbellino(e, a, at, dir)
		&"brujula": _brujula(e, a, at, dir)
		_: _de_cerca(e, a, dir)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura: la marca principal gira con el blanco.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var dir := V._flat(to)
	var base := e.global_position
	var at := V._clamped(e, a, base + dir)
	match StringName(a.fx):
		# Los circuitos: el terreno donde se van a clavar los bornes. El cable se avisa después, tramo por tramo.
		&"panal": return Telegraph.spawn(e, &"circle", at, dir, 3.4, 0.0, col, w)
		&"siembra": return Telegraph.spawn(e, &"line", base, dir, reach, 1.0, col, w)
		&"comba": return Telegraph.spawn(e, &"cone", base, dir, reach, 76.0, col, w)
		&"cano": return Telegraph.spawn(e, &"line", base, dir, 2.4, 1.0, col, w)
		&"escalera": return Telegraph.spawn(e, &"circle", at, dir, 2.0, 0.0, col, w)
		&"hervor": return Telegraph.spawn(e, &"circle", at, dir, 4.2, 0.0, col, w)
		&"cruce": return Telegraph.spawn(e, &"circle", at, dir, 1.0, 0.0, col, w)
		&"granizo": return Telegraph.spawn(e, &"circle", at, dir, 3.0, 0.0, col, w)
		&"compuertas": return Telegraph.spawn(e, &"line", base, dir, reach, 8.8, col, w)
		&"cascara": return Telegraph.spawn(e, &"circle", at, dir, 2.7, 0.0, col, w)
		&"ramas": return Telegraph.spawn(e, &"cone", base, dir, reach, 50.0, col, w)
		&"soles": return Telegraph.spawn(e, &"circle", at, dir, 3.6, 0.0, col, w)
		&"tierra": return Telegraph.spawn(e, &"circle", at, dir, 6.2, 0.0, col, w)
		&"caliz": return Telegraph.spawn(e, &"circle", at, dir, 3.8, 0.0, col, w)
		&"lazo": return Telegraph.spawn(e, &"circle", base, dir, 1.6, 0.0, col, w)
		&"estornudo": return Telegraph.spawn(e, &"line", base, dir, reach, 3.6, col, w)
		&"miradas": return Telegraph.spawn(e, &"circle", at, dir, 1.4, 0.0, col, w)
		&"goteo": return Telegraph.spawn(e, &"circle", at, dir, 1.0, 0.0, col, w)
		&"torbellino": return Telegraph.spawn(e, &"circle", at, dir, 3.2, 0.0, col, w)
		&"brujula": return Telegraph.spawn(e, &"circle", at, dir, 4.6, 0.0, col, w)
		# Los de cerca: la forma del primer golpe.
		&"aguijon": return Telegraph.spawn(e, &"line", base, dir, reach, 0.8, col, w)
		&"cavada": return Telegraph.spawn(e, &"line", base, dir, reach, 1.0, col, w)
		&"corte": return Telegraph.spawn(e, &"cone", base, dir, reach, 190.0, col, w)
		&"purga": return Telegraph.spawn(e, &"circle", base, dir, 2.0, 0.0, col, w)
		&"dentera": return Telegraph.spawn(e, &"line", base, dir, reach, 1.2, col, w)
		&"cucharazo": return Telegraph.spawn(e, &"cone", base, dir, reach, 120.0, col, w)
		&"manga": return Telegraph.spawn(e, &"cone", base, dir, reach, 180.0, col, w)
		&"granza": return Telegraph.spawn(e, &"cone", base, dir, reach, 110.0, col, w)
		&"portones": return Telegraph.spawn(e, &"line", base, dir, reach, 1.6, col, w)
		&"rodada": return Telegraph.spawn(e, &"line", base, dir, reach, 1.4, col, w)
		&"latigo": return Telegraph.spawn(e, &"circle", at, dir, 1.3, 0.0, col, w)
		&"mordisco": return Telegraph.spawn(e, &"line", base, dir, reach, 1.6, col, w)
		&"picas": return Telegraph.spawn(e, &"cone", base, dir, reach, 60.0, col, w)
		&"petalos": return Telegraph.spawn(e, &"circle", base, dir, reach, 0.0, col, w)
		&"tronco": return Telegraph.spawn(e, &"line", base, dir, reach, 1.3, col, w)
		&"cabezazo": return Telegraph.spawn(e, &"line", base, dir, reach, 1.1, col, w)
		&"vistazo": return Telegraph.spawn(e, &"cone", base, dir, reach, 28.0, col, w)
		&"roseta": return Telegraph.spawn(e, &"cone", base, dir, reach, 64.0, col, w)
		&"sorbo": return Telegraph.spawn(e, &"circle", base, dir, reach, 0.0, col, w)
		&"picotazo": return Telegraph.spawn(e, &"line", base, dir, reach, 0.8, col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.4, 0.0, col, w)


# --- Con qué se arma un circuito ---

## El punto apoyado en el terreno: en una loma los bornes no quedan enterrados ni en el aire.
static func _piso(at: Vector3) -> Vector3:
	var y := World.ground_y(at)
	return Vector3(at.x, y, at.z) if absf(y - at.y) < 4.0 else at

## Punto de un círculo acostado alrededor de `at`, contando desde `dir`.
static func _ronda(at: Vector3, dir: Vector3, grados: float, r: float) -> Vector3:
	return _piso(at + dir.rotated(Vector3.UP, deg_to_rad(grados)) * r)

## Un borne clavado: el anillo dice cuánto falta para que sirva, y el palito de luz dónde está.
static func _borne(e: Enemy, a: Dictionary, at: Vector3, t: float, col := AZUL) -> void:
	Telegraph.spawn(e, &"circle", at, Vector3.FORWARD, 0.42, 0.0, col, t, true)
	EnemyAttacks.beam_visual(e, at, at + HOMBRO * 2.0, StringName(a.element), 0.045)

## Avisa un tramo de cable y a los `t` segundos le da corriente. `cuenta` se comparte en un mismo golpe: nadie cobra más de dos veces.
static func _cable(e: Enemy, a: Dictionary, desde: Vector3, hasta: Vector3, t: float, mult: float, cuenta: Dictionary, ancho := 1.1, se_salta := false) -> void:
	Telegraph.spawn(e, &"line", desde, V._flat(hasta - desde), V._flat(hasta - desde).length(), ancho, AZUL, t, true)
	V._later(e, t, func() -> void: _corriente(e, a, desde, hasta, mult, cuenta, ancho, se_salta))

## La chispa cruza de borne a borne con un codo en el medio, y le pega al que esté tocando el tramo.
static func _corriente(e: Enemy, a: Dictionary, desde: Vector3, hasta: Vector3, mult: float, cuenta: Dictionary, ancho: float, se_salta := false) -> void:
	var elem := StringName(a.element)
	var codo := (desde + hasta) * 0.5 + HOMBRO * 1.9
	EnemyAttacks.beam_visual(e, desde + HOMBRO, codo, elem, 0.07)
	EnemyAttacks.beam_visual(e, codo, hasta + HOMBRO, elem, 0.07)
	EnemyFx.burst(e, hasta + HOMBRO, EnemyFx.color(elem), 10, 3.2)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var at := c.world_position()
		var p := Geometry3D.get_closest_point_to_segment(at, desde, hasta)
		if se_salta and at.y - p.y > 0.55: # la soga pasó por debajo de los pies
			continue
		if absf(at.y - p.y) < 2.2 and V._flat(at - p).length() <= ancho * 0.5 + 0.15:
			_cobrar(e, a, c, mult, cuenta)

static func _cobrar(e: Enemy, a: Dictionary, c: Combatant, mult: float, cuenta: Dictionary) -> void:
	var van := int(cuenta.get(c.uid, 0))
	if van < 2:
		cuenta[c.uid] = van + 1
		EnemyAttacks.strike(e, a, c, mult)

## Bornes en serie: la chispa va del primero al último. Si alguien pisa uno que todavía no le tocó, lo manda a tierra y ahí se termina.
static func _serie(e: Enemy, a: Dictionary, bornes: Array[Vector3], arranque: float, paso: float, mult: float) -> void:
	var cuenta := {}
	var linea := {"corte": bornes.size()}
	for k in bornes.size():
		_borne(e, a, bornes[k], arranque + paso * k)
	for k in range(1, bornes.size()):
		var prende := arranque + paso * k
		Telegraph.spawn(e, &"line", bornes[k - 1], V._flat(bornes[k] - bornes[k - 1]), V._flat(bornes[k] - bornes[k - 1]).length(), 0.9, AZUL, prende, true)
		V._later(e, prende, func() -> void:
			for j in range(k + 1, int(linea.corte)):
				if _pisado(e, bornes[j]):
					linea.corte = j
					Telegraph.spawn(e, &"circle", bornes[j], Vector3.FORWARD, 1.2, 0.0, VERDE, 0.8, true)
					EnemyFx.burst(e, bornes[j] + HOMBRO, VERDE, 18, 3.0)
					break
			if k < int(linea.corte):
				_corriente(e, a, bornes[k - 1], bornes[k], mult * (1.3 if k == bornes.size() - 1 else 1.0), cuenta, 0.9))

static func _pisado(e: Enemy, at: Vector3) -> bool:
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var d := c.world_position() - at
		if V._flat(d).length() < 0.75 and absf(d.y) < 1.5:
			return true
	return false

## Una porción de círculo entre los radios `r0` y `radio`; con 360 grados es un anillo. Sin espera pega ya: el aviso lo dio la preparación.
static func _tajo(e: Enemy, a: Dictionary, centro: Vector3, dir: Vector3, radio: float, grados: float, t: float, mult: float, cuenta: Dictionary, r0 := 0.0) -> void:
	if t > 0.0:
		Telegraph.spawn(e, &"cone" if grados < 360.0 else &"circle", centro, dir, radio, grados, AZUL, t, true)
		if r0 > 0.0:
			Telegraph.spawn(e, &"circle", centro, dir, r0, 0.0, VERDE, t, true)
	V._later(e, t, func() -> void:
		var medio := (r0 + radio) * 0.5
		for k in 5:
			var giro := deg_to_rad(grados) * ((k + 0.5) / 5.0 - 0.5)
			EnemyFx.burst(e, centro + dir.rotated(Vector3.UP, giro) * medio + HOMBRO, EnemyFx.color(StringName(a.element)), 7, 3.2)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - centro
			var plano := V._flat(d)
			if absf(d.y) < 2.4 and plano.length() >= r0 and plano.length() <= radio + 0.2 \
					and (grados >= 360.0 or plano.length() < 0.5 or rad_to_deg(dir.angle_to(plano)) <= grados * 0.5):
				_cobrar(e, a, c, mult, cuenta))

## Un golpe derecho de `ancho` metros, desde `desde` hacia `dir`.
static func _estoque(e: Enemy, a: Dictionary, desde: Vector3, dir: Vector3, largo: float, ancho: float, t: float, mult: float, cuenta: Dictionary) -> void:
	if t > 0.0:
		Telegraph.spawn(e, &"line", desde, dir, largo, ancho, AZUL, t, true)
	V._later(e, t, func() -> void:
		for k in 3:
			EnemyFx.burst(e, desde + dir * largo * (k + 1) / 3.0 + HOMBRO, EnemyFx.color(StringName(a.element)), 8, 3.0)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - desde
			var x := d.dot(dir)
			if x >= -0.3 and x <= largo + 0.2 and absf(d.dot(C._lado(dir))) <= ancho * 0.5 + 0.15 and absf(d.y) < 2.4:
				_cobrar(e, a, c, mult, cuenta))


# --- Los circuitos ---

## Abeja de cobre: un panal de seis lados. Se prenden salteados, tres y tres: se sale por los que están apagados, y conviene salir.
static func _panal(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	for k in 6:
		var uno := _ronda(at, dir, 60.0 * k, 3.4)
		_borne(e, a, uno, 1.4)
		_cable(e, a, uno, _ronda(at, dir, 60.0 * (k + 1), 3.4), 0.75 if k % 2 == 0 else 1.4, 0.7, cuenta)
	_tajo(e, a, _piso(at), dir, 2.3, 360.0, 2.1, 1.1, cuenta)

## Azadón fugitivo: siembra cinco semillas de metal en un surco y cada una brota un cable de costado, una para cada lado.
## La semilla que se pisa antes de brotar queda enterrada.
static func _siembra(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var largo := V._flat(at - e.global_position).length() + 1.6
	for k in 5:
		var semilla := _piso(e.global_position + dir * (1.4 + (largo - 1.4) * k / 4.0))
		var brota := 0.55 + 0.3 * k
		_borne(e, a, semilla, brota)
		var punta := _piso(semilla + C._lado(dir) * (3.0 if k % 2 == 0 else -3.0))
		V._later(e, brota - 0.5, func() -> void:
			if _pisado(e, semilla):
				EnemyFx.burst(e, semilla + HOMBRO, VERDE, 14, 2.4)
			else:
				_cable(e, a, semilla, punta, 0.5, 0.8, cuenta, 1.3))

## Barrilete de nimbo: el hilo mojado queda tirante hasta el piso y barre de un lado al otro como una soga de saltar. Se salta.
static func _comba(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var largo := minf(V._flat(at - e.global_position).length() + 2.5, float(a.range))
	var mano := 1.0 if randf() < 0.5 else -1.0
	for k in 4:
		_cable(e, a, _piso(e.global_position), _ronda(e.global_position, dir, mano * (33.0 - 22.0 * k), largo), 0.5 + 0.34 * k, 0.7, cuenta, 1.0, true)

## Caldera de rocío: el caño sale derecho, dobla en ángulo recto y vuelve a doblar. En cada codo la junta pierde vapor helado.
static func _cano(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var lado := C._lado(dir) * (2.4 if randf() < 0.5 else -2.4)
	var medio := e.global_position + dir * V._flat(at - e.global_position).length() * 0.5
	var codos: Array[Vector3] = [_piso(e.global_position), _piso(medio), _piso(medio + lado), _piso(at + lado), _piso(at), _piso(at - lado)]
	for k in range(1, codos.size()):
		var t := 0.35 + 0.3 * k
		_cable(e, a, codos[k - 1], codos[k], t, 0.6, cuenta, 0.9)
		C._area(e, a, codos[k], t + 0.15, 0.45, {"radius": 1.15, "linger": 1.2, "tick": 0.6})

## Comadreja de vid: dos guías de parra a los costados y cinco travesaños que se prenden de atrás para adelante.
## Al final se encienden las guías: el que se quedó en el medio, entre dos escalones, no tiene que correr.
static func _escalera(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var lado := C._lado(dir) * 2.0
	for k in 5:
		var escalon := at + dir * (4.0 - 2.0 * k)
		_borne(e, a, _piso(escalon + lado), 2.4)
		_borne(e, a, _piso(escalon - lado), 2.4)
		_cable(e, a, _piso(escalon - lado), _piso(escalon + lado), 0.55 + 0.3 * k, 0.7, cuenta, 0.9)
	for s: float in [-1.0, 1.0]:
		_cable(e, a, _piso(at + dir * 4.0 + lado * s), _piso(at - dir * 4.0 + lado * s), 2.4, 0.9, cuenta, 1.0)

## Cucharón del cielo: revuelve de afuera para adentro. Ocho bornes en caracol, en serie: pisar uno apagado corta el hervor.
static func _hervor(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var bornes: Array[Vector3] = []
	for k in 8:
		bornes.append(_ronda(at, dir, 180.0 + 75.0 * k, 4.2 - 0.56 * k))
	_serie(e, a, bornes, 0.5, 0.24, 0.75)

## Espantacielo: abre los brazos y el temporal lo copia en el suelo. Primero la cruz, después la misma cruz torcida.
static func _cruce(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	for k in 4:
		var torcida := 45.0 if k >= 2 else 0.0
		var ang := 90.0 * (k % 2) + torcida
		_cable(e, a, _ronda(at, dir, ang + 180.0, 4.8), _ronda(at, dir, ang, 4.8), 0.7 if k < 2 else 1.5, 0.85, cuenta, 1.4)

## Espiga de granizo: cuatro piedras caen en las esquinas y quedan de postes. Se conectan en diagonal y después por los lados.
static func _granizo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	for k in 4:
		var esquina := _ronda(at, dir, 45.0 + 90.0 * k, 3.4)
		C._area(e, a, esquina, 0.5 + 0.15 * k, 0.6, {"radius": 1.1, "knockback": 3.0})
		_cable(e, a, esquina, _ronda(at, dir, 135.0 + 90.0 * k, 3.4), 2.3, 0.7, cuenta, 1.0)
		if k < 2:
			_cable(e, a, esquina, _ronda(at, dir, 225.0 + 90.0 * k, 3.4), 1.6, 0.8, cuenta, 1.2)

## Granero errante: cuatro compuertas en la panza. Largan de a dos, salteadas: el que está en una calle seca tiene que cambiarse.
static func _compuertas(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var cuenta := {}
	var primero := randi() % 2
	for k in 4:
		var boca := e.global_position + C._lado(dir) * (-3.3 + 2.2 * k) + dir * 0.6
		_borne(e, a, _piso(boca), 0.8)
		_estoque(e, a, _piso(boca), dir, float(a.range) - 0.6, 2.0, 0.8 if k % 2 == primero else 1.65, 0.95, cuenta)

## Lima rodante: se pela sola. La cáscara envuelve al blanco por atrás y deja un hueco del lado de la lima; al final salta el jugo.
static func _cascara(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var mano := 1.0 if randf() < 0.5 else -1.0
	for k in 7:
		_cable(e, a, _ronda(at, dir, mano * (133.0 - 38.0 * k), 2.7), _ronda(at, dir, mano * (95.0 - 38.0 * k), 2.7), 0.5 + 0.14 * k, 0.65, cuenta, 1.0)
	_tajo(e, a, _piso(at), dir, 2.1, 360.0, 1.95, 1.0, cuenta)

## Semilla de nube: brota. Un tronco, dos ramas, cuatro ramitas: cada horqueta se prende después que la anterior.
static func _ramas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var largo := maxf(V._flat(at - e.global_position).length(), 3.0)
	var horqueta := _piso(e.global_position + dir * largo * 0.5)
	_cable(e, a, _piso(e.global_position), horqueta, 0.5, 0.7, cuenta)
	for s: float in [-1.0, 1.0]:
		var nudo := _ronda(horqueta, dir, 34.0 * s, largo * 0.5)
		_borne(e, a, nudo, 0.9)
		_cable(e, a, horqueta, nudo, 0.9, 0.7, cuenta)
		for q: float in [-1.0, 1.0]:
			_cable(e, a, nudo, _ronda(nudo, dir, 34.0 * s + 38.0 * q, 3.2), 1.35, 0.8, cuenta)

## Oruga de siete soles: siete mediodías en ronda, uno detrás de otro. Cuando están todos, se unen salteando dos: el centro queda a la sombra.
static func _soles(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var paso := 360.0 / 7.0
	for k in 7:
		var sol := _ronda(at, dir, paso * k, 3.6)
		C._area(e, a, sol, 0.5 + 0.18 * k, 0.6, {"radius": 1.05})
		_cable(e, a, sol, _ronda(at, dir, paso * (k + 2), 3.6), 2.5, 0.9, cuenta, 0.8)
	Telegraph.spawn(e, &"circle", _piso(at), dir, 1.5, 0.0, VERDE, 2.5, true)

## Pararrayos tuerto: clava tres jabalinas pero solo una baja a tierra, la verde. Descarga todo el campo menos al lado de esa.
static func _tierra(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var centro := _piso(at)
	var buena := randi() % 3
	var jabalinas: Array[Vector3] = []
	for k in 3:
		jabalinas.append(_ronda(at, dir, 60.0 + 120.0 * k, 3.3))
		_borne(e, a, jabalinas[k], 1.9, VERDE if k == buena else AZUL)
	Telegraph.spawn(e, &"circle", centro, dir, 6.2, 0.0, AZUL, 1.9, true)
	Telegraph.spawn(e, &"circle", jabalinas[buena], dir, 1.6, 0.0, VERDE, 1.9, true)
	V._later(e, 1.9, func() -> void:
		EnemyAttacks.beam_visual(e, centro + Vector3.UP * 9.0, jabalinas[buena], StringName(a.element), 0.16)
		for k in 3:
			_corriente(e, a, jabalinas[k], jabalinas[(k + 1) % 3], 0.0, {}, -1.0) # solo se ve: el daño lo decide la distancia a la verde
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var d := c.world_position() - centro
			if V._flat(d).length() <= 6.2 and absf(d.y) < 3.5 and V._flat(c.world_position() - jabalinas[buena]).length() > 1.7:
				EnemyAttacks.strike(e, a, c, 1.3))

## Pistilo eléctrico: se abre como flor, cinco nervaduras desde el centro, y después cierra el borde de los pétalos.
static func _caliz(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	for k in 5:
		var punta := _ronda(at, dir, 72.0 * k, 3.8)
		_cable(e, a, _piso(at), punta, 0.75, 0.85, cuenta, 1.0)
		_cable(e, a, punta, _ronda(at, dir, 72.0 * (k + 1), 3.8), 1.6, 0.8, cuenta, 1.2)

## Poste de raíces: dos raíces salen por abajo, una por cada lado, y se buscan detrás del blanco. Si se tocan, el lazo revienta.
static func _lazo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var fondo := _piso(at + dir * 2.8)
	for s: float in [-1.0, 1.0]:
		var panza := _piso(at + C._lado(dir) * 2.9 * s)
		_cable(e, a, _piso(e.global_position), panza, 0.65, 0.7, cuenta, 1.2)
		_borne(e, a, panza, 1.2)
		_cable(e, a, panza, fondo, 1.2, 0.7, cuenta, 1.2)
	_tajo(e, a, _piso(at), dir, 2.3, 360.0, 1.95, 1.2, cuenta)

## Rábano de rayo: estornuda y la chispa rebota en zigzag. Va en serie: pisar un borne apagado la manda a tierra.
static func _estornudo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var largo := V._flat(at - e.global_position).length() + 2.0
	var bornes: Array[Vector3] = [_piso(e.global_position)]
	for k in range(1, 7):
		bornes.append(_piso(e.global_position + dir * largo * k / 6.0 + C._lado(dir) * (1.5 if k % 2 == 0 else -1.5)))
	_serie(e, a, bornes, 0.35, 0.18, 0.8)

## Racimo de ojos: cuatro granos ruedan alrededor y miran al blanco por turno. Cada mirada apunta a donde está, no a donde estaba.
static func _miradas(e: Enemy, a: Dictionary, at: Vector3) -> void:
	var cuenta := {}
	for k in 4:
		var grano := _ronda(at, Vector3.FORWARD, 35.0 + 100.0 * k, 4.4)
		var abre := 0.3 + 0.5 * k
		_borne(e, a, grano, abre + 0.5)
		V._later(e, abre, func() -> void:
			var mira := V._flat(C._ahora(e, a, at) - grano)
			if mira.length() > 0.3:
				_cable(e, a, grano, _piso(grano + mira.normalized() * 8.0), 0.5, 0.7, cuenta, 0.9))

## Regadera nocturna: gotea donde uno va pisando y la corriente recorre los charcos en ese orden. El camino lo dibuja el que escapa.
static func _goteo(e: Enemy, a: Dictionary, at: Vector3) -> void:
	var charcos: Array[Vector3] = []
	for k in 6:
		V._later(e, 0.28 * k, func() -> void:
			var charco := _piso(C._ahora(e, a, at))
			charcos.append(charco)
			Telegraph.spawn(e, &"circle", charco, Vector3.FORWARD, 0.8, 0.0, AZUL, 2.0 - 0.28 * k + 0.16 * k, true)
			EnemyFx.burst(e, charco + HOMBRO, EnemyFx.color(StringName(a.element)), 8, 1.6))
	V._later(e, 1.55, func() -> void:
		var cuenta := {}
		for k in charcos.size():
			C._area(e, a, charcos[k], 0.45 + 0.16 * k, 0.5, {"radius": 0.8})
			if k > 0 and V._flat(charcos[k] - charcos[k - 1]).length() > 0.3:
				_cable(e, a, charcos[k - 1], charcos[k], 0.45 + 0.16 * k, 0.7, cuenta, 0.9))

## Taza de tempestad: un cuadrado de té que gira a los saltos alrededor del blanco. Adentro se está bien, hasta que se cae el fondo.
static func _torbellino(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	for vuelta in 3:
		V._later(e, 0.45 * vuelta, func() -> void:
			for k in 4:
				var ang := 90.0 * k + 30.0 * vuelta
				_cable(e, a, _ronda(at, dir, ang, 4.2), _ronda(at, dir, ang + 90.0, 4.2), 0.55, 0.65, cuenta, 1.0))
	_tajo(e, a, _piso(at), dir, 2.6, 360.0, 2.1, 1.1, cuenta)

## Veleta sin norte: cuatro cuadrantes, y la aguja los recorre en el sentido del reloj. Se escapa caminando con ella, no contra ella.
static func _brujula(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuenta := {}
	var centro := _piso(at)
	for k in 4:
		var cuarto := dir.rotated(Vector3.UP, deg_to_rad(180.0 - 90.0 * k))
		_borne(e, a, _ronda(at, cuarto, 45.0, 4.6), 0.65 + 0.42 * k)
		_tajo(e, a, centro, cuarto, 4.6, 90.0, 0.65 + 0.42 * k, 0.8, cuenta)
		V._later(e, 0.65 + 0.42 * k, func() -> void:
			EnemyAttacks.beam_visual(e, centro + HOMBRO, centro + cuarto * 4.6 + HOMBRO, StringName(a.element), 0.08))


# --- De cerca ---

## El primer golpe sale con el aviso ya dado; el segundo trae el suyo.
static func _de_cerca(e: Enemy, a: Dictionary, dir: Vector3) -> void:
	var base := e.global_position
	var alcance := float(a.range)
	var lado := C._lado(dir)
	var cuenta := {}
	match StringName(a.fx):
		&"aguijon": # pica, se acomoda y vuelve a picar adonde el blanco se corrió
			_estoque(e, a, base, dir, alcance, 0.8, 0.0, 0.8, cuenta)
			V._later(e, 0.15, func() -> void:
				_estoque(e, a, e.global_position, V._dir(e, C._ahora(e, a, base + dir)), alcance, 0.8, 0.45, 0.8, cuenta))
		&"cavada": # la hoja entra derecha; el terrón sale después, en la punta
			_estoque(e, a, base, dir, alcance, 1.0, 0.0, 0.9, cuenta)
			_tajo(e, a, base + dir * alcance, dir, 1.6, 360.0, 0.55, 0.7, cuenta)
		&"corte": # una pasada de ala a ala, y la cola de moños que llega tarde y más lejos
			_tajo(e, a, base, dir, alcance, 190.0, 0.0, 0.85, cuenta)
			_tajo(e, a, base, dir, alcance + 1.4, 190.0, 0.5, 0.6, cuenta, alcance - 0.6)
		&"purga": # abre las canillas al ras y la presión se va para afuera
			_tajo(e, a, base, dir, 2.0, 360.0, 0.0, 0.8, cuenta)
			_tajo(e, a, base, dir, alcance, 360.0, 0.55, 0.7, cuenta, 2.0)
		&"dentera": # el salto muerde adelante; la cola barre a los que se fueron para atrás
			_estoque(e, a, base, dir, alcance, 1.2, 0.0, 0.9, cuenta)
			_tajo(e, a, base, -dir, 2.4, 200.0, 0.45, 0.6, cuenta)
		&"cucharazo": # tres tercios de vuelta: adelante, a un lado y al otro. Pegado al mango no llega
			for k in 3:
				_tajo(e, a, base, dir.rotated(Vector3.UP, deg_to_rad(-120.0 * k)), alcance, 120.0, 0.35 * k, 0.8, cuenta, 0.9)
		&"manga": # un brazo adelante y, con el mismo envión, el otro atrás
			_tajo(e, a, base, dir, alcance, 180.0, 0.0, 1.0, cuenta)
			_tajo(e, a, base, -dir, alcance, 180.0, 0.5, 0.7, cuenta)
		&"granza": # el grano vuela lejos de la espiga; el que se pegó al tallo recibe lo que cae
			_tajo(e, a, base, dir, alcance, 110.0, 0.0, 0.85, cuenta, 1.4)
			_tajo(e, a, base, dir, 1.5, 360.0, 0.55, 0.7, cuenta)
		&"portones": # muerde en el medio y las hojas golpean contra las paredes, una de cada lado
			_estoque(e, a, base, dir, alcance, 1.6, 0.0, 1.0, cuenta)
			for s: float in [-1.0, 1.0]:
				_tajo(e, a, base, dir.rotated(Vector3.UP, deg_to_rad(66.0) * s), alcance, 76.0, 0.6, 0.6, cuenta)
		&"rodada": # pasa, y vuelve un poco corrida
			_estoque(e, a, base, dir, alcance, 1.4, 0.0, 0.8, cuenta)
			_estoque(e, a, base + dir * alcance + lado * 1.3, -dir, alcance, 1.4, 0.6, 0.8, cuenta)
		&"latigo": # las raicitas tantean: donde estaba y, enseguida, donde está
			_tajo(e, a, base + dir * minf(alcance, 1.8), dir, 1.3, 360.0, 0.0, 0.7, cuenta)
			V._later(e, 0.1, func() -> void:
				_tajo(e, a, _piso(C._ahora(e, a, base + dir * 1.8)), dir, 1.2, 360.0, 0.5, 0.8, cuenta))
		&"mordisco": # tres bocados que avanzan
			for k in 3:
				_tajo(e, a, base + dir * (0.9 + 1.15 * k), dir, 0.95, 360.0, 0.28 * k, 0.75, cuenta)
		&"picas": # las dos picas se cruzan adelante: en la punta queda un hueco entre las dos
			for s: float in [-1.0, 1.0]:
				_estoque(e, a, base + lado * 0.7 * s, dir.rotated(Vector3.UP, deg_to_rad(24.0) * s), alcance, 0.8, 0.0 if s < 0.0 else 0.3, 0.8, cuenta)
		&"petalos": # los pétalos barren afuera y después se cierran sobre lo que quedó
			_tajo(e, a, base, dir, alcance, 360.0, 0.0, 0.7, cuenta, 1.3)
			_tajo(e, a, base, dir, 1.8, 360.0, 0.5, 0.9, cuenta)
		&"tronco": # se deja caer entero, y la cruceta golpea a lo ancho en la punta
			_estoque(e, a, base, dir, alcance, 1.3, 0.0, 1.2, cuenta)
			_estoque(e, a, base + dir * (alcance - 0.4) - lado * 1.9, lado, 3.8, 1.0, 0.3, 0.6, cuenta)
		&"cabezazo": # la frente, y el penacho que se sacude alrededor
			_estoque(e, a, base, dir, alcance, 1.1, 0.0, 0.8, cuenta)
			_tajo(e, a, base, dir, 1.7, 360.0, 0.5, 0.6, cuenta)
		&"vistazo": # mira de frente, a la izquierda y a la derecha
			var giros: Array[float] = [0.0, 40.0, -40.0]
			for k in 3:
				_tajo(e, a, base, dir.rotated(Vector3.UP, deg_to_rad(giros[k])), alcance, 28.0, 0.38 * k, 0.8, cuenta)
		&"roseta": # el chorro, y los charcos fríos que deja
			_tajo(e, a, base, dir, alcance, 64.0, 0.0, 0.7, cuenta)
			for k in 3:
				C._area(e, a, _piso(base + dir * (1.4 + 0.9 * k) + lado * (0.8 * (k - 1))), 0.45 + 0.1 * k, 0.4, {"radius": 0.85, "linger": 1.4, "tick": 0.7})
		&"sorbo": # aspira hacia la taza y después escupe
			C._area(e, a, base, 0.0, 0.3, {"radius": alcance, "pull": 6.0})
			_tajo(e, a, base, dir, 2.0, 360.0, 0.6, 1.0, cuenta)
		&"picotazo": # pica de frente y el envión lo pone de través: la flecha pega de punta y de cola
			_estoque(e, a, base, dir, alcance, 0.8, 0.0, 0.8, cuenta)
			_estoque(e, a, base - lado * alcance, lado, alcance * 2.0, 0.9, 0.5, 0.7, cuenta)

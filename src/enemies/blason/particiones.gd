extends RefCounted
## Los cuarenta golpes de las bestias del Castillo sin Blasón (Valle de Ceniza): dos por especie, uno de cerca y uno grande, ninguno
## repetido. En data: "shape": &"blason", "fx": cuál. Donde se paran, el suelo se vuelve escudo: cada golpe grande dibuja una pieza
## de heráldica y la deja caer por colores, siempre en el mismo orden. Lo que no está pintado es campo libre.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## seguir al blanco y dejar charcos

## El orden en que caen: gules, azur, sinople, púrpura y plata. Es la regla que enseña Fadrique.
const TINTES: Array[Color] = [Color("ff3b30"), Color("3a7bff"), Color("35d46a"), Color("b44dff"), Color("f2f0ff")]
const ORO := Color("ffcf5a") ## el campo, mientras prepara
const AVISO := 0.6 ## lo que tarda en caer el primer color
const TURNO := 0.5 ## y cada uno de los que siguen

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	match StringName(a.fx):
		&"zarpada_rampante": _zarpada_rampante(e, a, o, dir, r)
		&"pico_y_coz": _pico_y_coz(e, a, o, dir, r)
		&"cornada_alta": _cornada_alta(e, a, o, dir, r)
		&"doble_picotazo": _doble_picotazo(e, a, o, dir, r)
		&"navajazo": _navajazo(e, a, o, dir, r)
		&"collarada": _collarada(e, a, o, dir, r)
		&"revolcada": _revolcada(e, a, o, dir, r)
		&"raigones": _raigones(e, a, o, dir)
		&"anillada": _anillo(e, a, 0.0, 2, o, 1.5, r, 1.0)
		&"almenada": _almenada(e, a, o, dir, r)
		&"floreo": _floreo(e, a, o, dir, r)
		&"cimera": _cimera(e, a, o, dir, r)
		&"aletada": _aletada(e, a, o, dir, r)
		&"cenit": _cenit(e, a, o, r)
		&"dos_puntas": _dos_puntas(e, a, o, dir)
		&"patada_doble": _patada_doble(e, a, o, dir, r)
		&"rasante": _rasante(e, a, o, dir, r)
		&"corola": _corola(e, a, o, dir, r)
		&"orejas": _orejas(e, a, o, dir, r)
		&"saeta": _saeta(e, a, V._clamped(e, a, locked))
		&"partido": _partido(e, a, V._clamped(e, a, locked), dir)
		&"cuartelado": _cuartelado(e, a, V._clamped(e, a, locked), dir)
		&"palo_flancos": _palo_flancos(e, a, o, dir, r)
		&"aspa": _aspa(e, a, V._clamped(e, a, locked), dir)
		&"cheuron": _cheuron(e, a, o, dir)
		&"bordura": _bordura(e, a, V._clamped(e, a, locked), dir)
		&"faja_ondeada": _faja_ondeada(e, a, V._clamped(e, a, locked), dir)
		&"arrancado": _arrancado(e, a, o, dir, r)
		&"burelado": _burelado(e, a, o, dir)
		&"mazonado": _mazonado(e, a, o, dir)
		&"banda": _banda(e, a, dir, locked)
		&"lambrequines": _lambrequines(e, a, o, dir)
		&"eslabones": _eslabones(e, a, o, V._clamped(e, a, locked))
		&"figurado": _figurado(e, a, o, dir, r)
		&"orla": _orla(e, a, V._clamped(e, a, locked), dir)
		&"herraduras": _herraduras(e, a, V._clamped(e, a, locked), dir)
		&"sembrado": _sembrado(e, a, V._clamped(e, a, locked), dir)
		&"lis": _lis(e, a, V._clamped(e, a, locked), dir)
		&"jirones": _jirones(e, a, o, dir)
		&"ocho_nudo": _ocho_nudo(e, a, V._clamped(e, a, locked), dir)

## Aviso en el suelo mientras prepara: de cerca, por dónde pega; de lejos, el campo dorado donde va a salir el escudo.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._flat(to)
	var o := e.global_position
	match StringName(a.fx):
		&"anillada", &"cenit": return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, col, w)
		&"cornada_alta", &"cimera", &"patada_doble", &"rasante", &"almenada":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"saeta": return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + dir), dir, 1.0, 0.0, col, w)
		&"palo_flancos", &"arrancado", &"burelado", &"mazonado", &"cheuron":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 6.0)), ORO, w)
		&"lambrequines", &"figurado", &"jirones":
			return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, ORO, w)
	if StringName(a.get("kind", "")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 100.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + dir), dir, float(a.get("radius", 4.0)), 0.0, ORO, w)


# --- Las piezas del escudo ---

static func _gira(dir: Vector3, grados: float) -> Vector3:
	return dir.rotated(Vector3.UP, deg_to_rad(grados))

static func _turno(k: int) -> float:
	return AVISO + TURNO * k

## El castillo está en una loma: cada marca se apoya donde hay piso.
static func _piso(p: Vector3) -> Vector3:
	var y := SpellVfx.floor_y(p + Vector3.UP * 2.0, 3.5)
	return p if is_nan(y) else Vector3(p.x, y, p.z)

## A los `t` segundos pega a quien esté adentro. `ya` se comparte entre piezas del mismo color: un color pega una sola vez.
static func _cae(e: Enemy, a: Dictionary, t: float, tinte: int, centro: Vector3, mult: float, ya: Dictionary, dentro: Callable) -> void:
	V._later(e, t, func() -> void:
		EnemyFx.burst(e, centro + Vector3.UP * 0.2, TINTES[tinte], 8, 3.5)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var p := c.world_position()
			if ya.has(c.uid) or absf(p.y - centro.y) > 2.5 or not dentro.call(V._flat(p)):
				continue
			ya[c.uid] = true
			EnemyAttacks.strike(e, a, c, mult))

## Una tira que nace en `at` y va hacia `dir`.
static func _palo(e: Enemy, a: Dictionary, t: float, tinte: int, at: Vector3, dir: Vector3, largo: float, ancho: float, mult: float, ya := {}) -> void:
	var o := V._flat(at)
	var l := C._lado(dir)
	Telegraph.spawn(e, &"line", _piso(at), dir, largo, ancho, TINTES[tinte], t, true)
	_cae(e, a, t, tinte, _piso(at + dir * largo * 0.5), mult, ya, func(p: Vector3) -> bool:
		var d := p - o
		return d.dot(dir) > -0.3 and d.dot(dir) < largo + 0.3 and absf(d.dot(l)) < ancho * 0.5 + 0.3)

## Una cuña con la punta en `at`, abierta `grados` alrededor de `dir`.
static func _cuna(e: Enemy, a: Dictionary, t: float, tinte: int, at: Vector3, dir: Vector3, r: float, grados: float, mult: float, ya := {}) -> void:
	var o := V._flat(at)
	Telegraph.spawn(e, &"cone", _piso(at), dir, r, grados, TINTES[tinte], t, true)
	_cae(e, a, t, tinte, _piso(at + dir * r * 0.6), mult, ya, func(p: Vector3) -> bool:
		var d := p - o
		return d.length() < r + 0.3 and (d.length() < 0.4 or rad_to_deg(dir.angle_to(d)) < grados * 0.5 + 2.0))

## Un roel: la bola pintada de los escudos.
static func _roel(e: Enemy, a: Dictionary, t: float, tinte: int, at: Vector3, r: float, mult: float, ya := {}) -> void:
	var o := V._flat(at)
	var suelo := _piso(at)
	Telegraph.spawn(e, &"circle", suelo, Vector3.FORWARD, r, 0.0, TINTES[tinte], t, true)
	_cae(e, a, t, tinte, suelo, mult, ya, func(p: Vector3) -> bool: return p.distance_to(o) < r + 0.3)

## Un anillo hecho de doce tiras; adentro no pasa nada.
static func _anillo(e: Enemy, a: Dictionary, t: float, tinte: int, at: Vector3, r0: float, r1: float, mult: float, ya := {}) -> void:
	var o := V._flat(at)
	var medio := (r0 + r1) * 0.5
	var largo := 2.0 * medio * tan(PI / 12.0)
	for k in 12:
		var d := _gira(Vector3.FORWARD, 30.0 * k)
		var l := C._lado(d)
		Telegraph.spawn(e, &"line", _piso(at + d * medio - l * largo * 0.5), l, largo, r1 - r0, TINTES[tinte], t, true)
	_cae(e, a, t, tinte, _piso(at), mult, ya, func(p: Vector3) -> bool:
		return p.distance_to(o) > r0 - 0.2 and p.distance_to(o) < r1 + 0.3)


# --- De cerca ---

## León rampante: una mano, la otra, y las dos juntas con el cuerpo encima.
static func _zarpada_rampante(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_cuna(e, a, 0.0, 0, o, _gira(dir, 38.0), r, 80.0, 0.6)
	_cuna(e, a, 0.25, 0, o, _gira(dir, -38.0), r, 80.0, 0.6)
	_cuna(e, a, 0.5, 1, o, dir, r + 0.4, 50.0, 0.8)

## Grifo tenante: pica adelante y, al que se le fue por atrás, la coz.
static func _pico_y_coz(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_palo(e, a, 0.0, 0, o, dir, r, 1.1, 0.9)
	_cuna(e, a, 0.4, 1, o, -dir, r, 110.0, 1.0)

## Unicornio de barda: estocada larga y flaca, y después barre con el cuerno lo que quedó cerca.
static func _cornada_alta(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_palo(e, a, 0.0, 0, o, dir, r, 0.9, 1.0)
	_cuna(e, a, 0.35, 1, o, _gira(dir, 40.0), r * 0.65, 110.0, 0.6)

## Águila bicéfala: cada cabeza pica para su lado. Derecho adelante no mira ninguna, hasta que se dan cuenta.
static func _doble_picotazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for s: float in [-1.0, 1.0]:
		_palo(e, a, 0.0, 0, o, _gira(dir, 20.0 * s), r, 0.8, 0.8)
	_palo(e, a, 0.4, 1, o, dir, r * 0.8, 0.8, 0.7)

## Jabalí de defensa: entra por el medio y abre para los costados.
static func _navajazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_cuna(e, a, 0.0, 0, o, dir, r, 40.0, 0.8)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_cuna(e, a, 0.3, 1, o, _gira(dir, 55.0 * s), r, 62.0, 0.8, ya)

## Oso del collarín: los brazos vienen de los costados y se cierran en el medio.
static func _collarada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_cuna(e, a, 0.0, 0, o, _gira(dir, 65.0 * s), r, 80.0, 0.5, ya)
	_roel(e, a, 0.35, 1, o + dir * 1.7, 1.3, 1.0)

## Delfín ondeado: una vuelta entera de cola, primero un costado y después el otro.
static func _revolcada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_cuna(e, a, 0.0, 0, o, l, r, 180.0, 0.8)
	_cuna(e, a, 0.3, 1, o, -l, r, 180.0, 0.8)

## Árbol arrancado: cinco raíces brotan en abanico, una detrás de otra.
static func _raigones(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 5:
		_roel(e, a, 0.12 * k, k, o + _gira(dir, 60.0 - 30.0 * k) * 2.3, 0.75, 0.7)

## Torre donjonada: baja la dentadura de la reja; en seguida bajan los huecos.
static func _almenada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ya := {}
	for k in 4:
		_palo(e, a, 0.0, 0, o + l * (k - 1.5) * 1.3, dir, r, 0.55, 0.9, ya)
	var otra := {}
	for k in 3:
		_palo(e, a, 0.5, 1, o + l * (k - 1.0) * 1.3, dir, r, 0.55, 0.7, otra)

## Brazo armado: tajo ancho, y el revés más lejos y más cerrado.
static func _floreo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_cuna(e, a, 0.0, 0, o, _gira(dir, 15.0), r * 0.8, 120.0, 0.8)
	_cuna(e, a, 0.35, 1, o, _gira(dir, -15.0), r, 70.0, 0.8)

## Yelmo de lambrequines: cabezazo, y la cimera sigue de largo.
static func _cimera(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_roel(e, a, 0.0, 0, o + dir * 1.3, 1.1, 0.9)
	_palo(e, a, 0.35, 1, o + dir * 1.8, dir, r - 1.8, 0.9, 0.7)

## Cisne encadenado: abre las alas y saca de encima lo que tiene a los lados y adelante. Por la espalda, donde está la cadena, no llega.
static func _aletada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_cuna(e, a, 0.0, 0, o, _gira(dir, 60.0 * s), r, 124.0, 1.0, ya)

## Sol figurado: quema debajo, y la corona sale hacia afuera.
static func _cenit(e: Enemy, a: Dictionary, o: Vector3, r: float) -> void:
	_roel(e, a, 0.0, 0, o, r * 0.55, 1.0)
	_anillo(e, a, 0.5, 1, o, r * 0.6, r, 0.7)

## Creciente volteado: cae con un cuerno, cae con el otro, y se sienta en el medio.
static func _dos_puntas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	_roel(e, a, 0.0, 0, o + _gira(dir, -42.0) * 2.2, 0.95, 0.8)
	_roel(e, a, 0.35, 1, o + _gira(dir, 42.0) * 2.2, 0.95, 0.8)
	_roel(e, a, 0.7, 2, o + dir * 1.9, 1.1, 0.7)

## Avestruz de herradura: un pie y el otro.
static func _patada_doble(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_palo(e, a, 0.0, 0, o + l * 0.35, dir, r, 0.8, 0.8)
	_palo(e, a, 0.35, 1, o - l * 0.35, dir, r + 0.5, 0.8, 1.0)

## Mirleta: pasa rozando y vuelve por el carril de al lado.
static func _rasante(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_palo(e, a, 0.0, 0, o, dir, r, 1.0, 0.9)
	_palo(e, a, 0.3, 1, o + dir * r + l * 1.1, -dir, r, 1.0, 0.7)

## Lis errante: abre tres pétalos y después los sépalos, que tapan los huecos.
static func _corola(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		_cuna(e, a, 0.0, 0, o, _gira(dir, 60.0 * (k - 1)), r, 34.0, 0.9, ya)
	var otra := {}
	for s: float in [-1.0, 1.0]:
		_cuna(e, a, 0.45, 2, o, _gira(dir, 30.0 * s), r * 0.75, 28.0, 0.6, otra)

## Pantera jironada: zarpazo corto, y por las orejas le salen dos chorros que nadie espera.
static func _orejas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_cuna(e, a, 0.0, 0, o, dir, r * 0.7, 60.0, 0.9)
	for s: float in [-1.0, 1.0]:
		_palo(e, a, 0.3, 1, o, _gira(dir, 72.0 * s), r, 0.9, 0.8)

## Guiverno anudado: el aguijón le pasa por arriba y deja veneno donde clavó.
static func _saeta(e: Enemy, a: Dictionary, at: Vector3) -> void:
	_roel(e, a, 0.0, 0, at, 1.0, 1.0)
	C._area(e, a, _piso(at), 0.4, 0.2, {"radius": 1.6, "linger": 2.4, "tick": 0.6, "knockback": 0.0})


# --- Los escudos ---

## Partido: medio campo de un color y medio del otro. Hay que estar en la mitad que ya cayó.
static func _partido(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	_cuna(e, a, _turno(0), 0, at, l, 4.4, 180.0, 0.9)
	_cuna(e, a, _turno(1) + 0.2, 1, at, -l, 4.4, 180.0, 0.9)

## Cuartelado: los cuarteles primero y cuarto; después, el segundo y el tercero.
static func _cuartelado(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for par in 2:
		var ya := {}
		for k in 2:
			_cuna(e, a, _turno(par), par, at, _gira(dir, 45.0 + 90.0 * par + 180.0 * k), 4.8, 88.0, 0.85, ya)

## Palo: la calle del medio, larguísima; cuando cae, los flancos.
static func _palo_flancos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_palo(e, a, _turno(0), 0, o, dir, r, 2.2, 1.0)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_palo(e, a, _turno(1), 1, o + l * s * 2.2, dir, r, 2.0, 0.8, ya)

## Aspa: una pierna, la otra y el nudo del medio.
static func _aspa(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 2:
		var d := _gira(dir, 45.0 - 90.0 * k)
		_palo(e, a, _turno(k), k, at - d * 5.0, d, 10.0, 1.7, 0.8)
	_roel(e, a, _turno(2), 2, at, 2.0, 0.7)

## Cheurones: tres techos a dos aguas que se le van adelantando.
static func _cheuron(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 3:
		var ya := {}
		var cumbre := o + dir * (3.6 + 3.2 * k)
		for s: float in [-1.0, 1.0]:
			_palo(e, a, _turno(k), k, cumbre, _gira(-dir, 52.0 * s), 4.4, 1.2, 0.75, ya)

## Bordura: cae el marco y, con todos adentro, cae el centro.
static func _bordura(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var ya := {}
	for k in 4:
		var d := _gira(dir, 90.0 * k)
		_palo(e, a, _turno(0), 0, at + d * 3.6 - C._lado(d) * 4.3, C._lado(d), 8.6, 1.4, 0.8, ya)
	_roel(e, a, _turno(2), 2, at, 2.5, 1.0)

## Fajas ondeadas: una ola que cruza de lado a lado; la segunda sube donde la primera bajaba.
static func _faja_ondeada(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for faja in 2:
		var ya := {}
		var s := 1.0 if faja == 0 else -1.0
		for k in 9:
			_roel(e, a, _turno(faja) + 0.05 * k, 1 + faja * 2, at + l * (k - 4.0) * 1.45 + dir * sin(k * 0.95) * 1.7 * s, 0.95, 0.8, ya)

## Árbol arrancado: el tronco es la calle del medio; las ramas salen de a pares, cada vez más lejos.
static func _arrancado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_palo(e, a, _turno(0), 0, o, dir, r, 1.3, 0.9)
	for k in 3:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			_palo(e, a, _turno(k + 1), k + 1, o + dir * r * (0.25 + 0.25 * k), _gira(dir, 52.0 * s), 3.8, 1.0, 0.7, ya)

## Burelado: el campo a rayas atravesadas. Pares, y después impares.
static func _burelado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var ya: Array[Dictionary] = [{}, {}]
	for k in 6:
		_palo(e, a, _turno(k % 2 * 2), k % 2 * 2, o + dir * (1.8 + 1.7 * k) - l * 4.5, l, 9.0, 1.5, 0.85, ya[k % 2])

## Mazonado: cuatro hiladas de ladrillo, trabadas, que se asientan de cerca a lejos.
static func _mazonado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for fila in 4:
		var ya := {}
		for k in 3:
			_palo(e, a, _turno(fila), fila, o + dir * (2.2 + 2.1 * fila) + l * ((k - 1.5) * 2.9 + (0.7 if fila % 2 == 0 else -0.7)), l, 2.3, 1.7, 0.75, ya)

## Brazo armado: banda, barra y palo, cada uno cruzando donde está parado el otro en ese momento.
static func _banda(e: Enemy, a: Dictionary, dir: Vector3, locked: Vector3) -> void:
	for k in 3:
		V._later(e, 0.05 + 0.7 * k, func() -> void:
			var d := _gira(dir, [45.0, -45.0, 0.0][k])
			_palo(e, a, AVISO, k, C._ahora(e, a, locked) - d * 5.0, d, 10.0, 1.6, 0.75))

## Lambrequines: dos trapos que se abren en espiral desde el yelmo.
static func _lambrequines(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for s in 2:
		for k in 8:
			_roel(e, a, _turno(0) + 0.25 * k, floori(k / 2.0), o + _gira(dir, 180.0 * s + 34.0 * k) * (1.5 + 0.85 * k), 0.9, 0.6)

## Cadena: eslabón por eslabón hasta el blanco, se cierra alrededor y aprieta.
static func _eslabones(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	for k in 6:
		_roel(e, a, 0.3 + 0.1 * k, 0, o.lerp(at, (k + 1) / 7.0), 0.65, 0.5)
	_anillo(e, a, _turno(1), 1, at, 2.3, 3.7, 0.8)
	_roel(e, a, _turno(3), 3, at, 2.2, 0.9)

## Sol figurado: cuatro rayos derechos y, entre medio, cuatro ondeados.
static func _figurado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var rectos := {}
	var torcidos := {}
	for k in 4:
		_palo(e, a, _turno(0), 0, o, _gira(dir, 90.0 * k), r, 1.3, 0.9, rectos)
		var d := _gira(dir, 45.0 + 90.0 * k)
		for j in 5:
			_roel(e, a, _turno(2), 2, o + d * (1.8 + 1.7 * j) + C._lado(d) * (0.7 if j % 2 == 0 else -0.7), 0.95, 0.8, torcidos)

## Orla: la luna rueda por el borde del escudo y vuelve por adentro, al revés.
static func _orla(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 12:
		_roel(e, a, _turno(0) + 0.14 * k, floori(k / 3.0), at + _gira(dir, 30.0 * k) * 4.6, 1.15, 0.7)
	for k in 6:
		_roel(e, a, _turno(4) + 0.12 * k, 4, at + _gira(dir, -60.0 * k) * 2.1, 1.1, 0.6)

## Herraduras: una adentro de la otra y abiertas al revés. La salida de la grande no es la de la chica.
static func _herraduras(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var grande := {}
	for k in 10:
		_roel(e, a, _turno(0), 0, at + _gira(dir, 45.0 + 30.0 * k) * 4.4, 1.1, 0.8, grande)
	var chica := {}
	for k in 6:
		_roel(e, a, _turno(1), 1, at + _gira(-dir, 52.5 + 51.0 * k) * 2.1, 1.0, 0.8, chica)

## Sembrado: el campo lleno de pájaros chiquitos, al tresbolillo; después, los lugares que quedaban.
static func _sembrado(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var ya: Array[Dictionary] = [{}, {}]
	for i in 5:
		for j in 5:
			var par := (i + j) % 2
			_roel(e, a, _turno(1 + par * 2) - TURNO, 1 + par * 2, at + dir * (i - 2.0) * 1.9 + l * (j - 2.0) * 1.9, 0.85, 0.85, ya[par])

## Lis: el pétalo del medio, los dos que se vuelcan y la faja que los ata.
static func _lis(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	_palo(e, a, _turno(0), 0, at - dir * 3.4, dir, 7.6, 1.5, 0.9)
	for s: float in [-1.0, 1.0]:
		for k in 5:
			var ang := deg_to_rad(200.0 - 52.0 * k)
			_roel(e, a, _turno(1) + 0.08 * k, 1, at + l * s * (2.7 + cos(ang) * 1.7) + dir * (0.9 + sin(ang) * 1.9), 0.95, 0.6)
	_palo(e, a, _turno(3), 3, at - dir * 1.7 - l * 3.2, l, 6.4, 1.3, 0.8)

## Jirones: ocho gajos de fuego alrededor, uno sí y uno no.
static func _jirones(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var ya: Array[Dictionary] = [{}, {}]
	for k in 8:
		_cuna(e, a, _turno(k % 2), k % 2, o, _gira(dir, 45.0 * k), 6.4, 42.0, 0.85, ya[k % 2])

## Nudo: un ocho acostado que se recorre entero. Lo último que cae es el cruce.
static func _ocho_nudo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 14:
		var th := TAU * (k + 0.5) / 14.0
		var f := 5.4 / (1.0 + sin(th) * sin(th))
		_roel(e, a, _turno(0) + 0.14 * k, floori(k * 4 / 14.0), at + l * cos(th) * f + dir * sin(th) * cos(th) * f * 1.3, 1.1, 0.65)
	_roel(e, a, _turno(4) + 0.3, 4, at, 2.6, 1.1)

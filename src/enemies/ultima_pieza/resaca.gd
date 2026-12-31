extends RefCounted
## Los cuarenta golpes de los invitados del Palacio de la Última Pieza (Reino Sumergido): dos por especie, uno de cerca y uno
## grande, ninguno repetido. En data: "shape": &"resaca", "fx": cuál. Acá todo lo que sale vuelve: los grandes van en turquesa,
## que apenas moja pero empuja, y regresan en coral, que es cuando duele. Quien mira la ida ya sabe por dónde va a ser la vuelta.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado, seguir al blanco y dejar charcos

const IDA := Color("3fd8d0") ## sale: moja poco y corre a cualquiera de lugar
const VUELTA := Color("ff6a5a") ## vuelve: pega de verdad
const MOJA := 0.25 ## lo que lastima la ida, comparado con la vuelta

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"caireles": _caireles(e, a, o, dir)
		&"cachetada_doble": _cachetada_doble(e, a, o, dir, r)
		&"cucharon": _cucharon(e, a, o, dir, r)
		&"sacudida": _sacudida(e, a, o, dir, r)
		&"asomada": _asomada(e, a, o, dir, r)
		&"gancho": _gancho(e, a, o, dir, r)
		&"asiento_real": _asiento_real(e, a, o, dir)
		&"dos_acordes": _dos_acordes(e, a, o, dir)
		&"estocada_afinada": _estocada_afinada(e, a, o, dir, r)
		&"enagua": _enagua(e, a, o, r)
		&"abanicazo": _abanicazo(e, a, o, dir, r)
		&"cubiertos": _cubiertos(e, a, o, dir, r)
		&"panzazo": _panzazo(e, a, o, dir, r)
		&"media_vuelta": _media_vuelta(e, a, o, dir, r)
		&"pua": _pua(e, a, o, dir, r)
		&"derrame": _derrame(e, a, o, dir, r)
		&"reverencia": _reverencia(e, a, o, dir, r)
		&"empolvada": _empolvada(e, a, o, r)
		&"portazo_doble": _portazo_doble(e, a, o, dir, r)
		&"puertas_abiertas": _puertas_abiertas(e, a, o, dir, r)
		&"arana_encendida": _arana_encendida(e, a, o, dir, r)
		&"seis_velas": _seis_velas(e, a, o, at)
		&"sopa_servida": _sopa_servida(e, a, o, dir, r)
		&"alfombra_larga": _alfombra_larga(e, a, o, dir, r)
		&"telon": _telon(e, a, at, dir)
		&"sombreros": _sombreros(e, a, o, dir, r)
		&"cortejo": _cortejo(e, a, at, dir)
		&"escala": _escala(e, a, o, dir)
		&"arco_y_vuelta": _arco_y_vuelta(e, a, o, dir)
		&"vuelo_de_falda": _vuelo_de_falda(e, a, o)
		&"varillas": _varillas(e, a, o, dir, r)
		&"mantelazo": _mantelazo(e, a, o, dir, r)
		&"reflejo": _reflejo(e, a, at, dir)
		&"un_dos_tres": _un_dos_tres(e, a, at, dir)
		&"disco_rayado": _disco_rayado(e, a, o, dir, r)
		&"brindis": _brindis(e, a, at, dir)
		&"bandeja": _bandeja(e, a, o, dir, r)
		&"polvareda": _polvareda(e, a, o, dir)
		&"hojas": _hojas(e, a, o, dir)
		&"guardarropa": _guardarropa(e, a, o, dir, r)

## Aviso en el suelo mientras prepara: de cerca, por dónde pega; de lejos, el agua que ya se está corriendo.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	match StringName(a.fx):
		&"enagua", &"empolvada", &"asiento_real": return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, col, w)
		&"asomada", &"estocada_afinada", &"pua", &"derrame", &"reverencia", &"gancho", &"cubiertos":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"panzazo": return Telegraph.spawn(e, &"circle", o + dir * 1.6, dir, 1.7, 0.0, col, w)
		&"alfombra_larga", &"bandeja", &"escala", &"arco_y_vuelta", &"polvareda", &"hojas", &"mantelazo":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 6.0)), IDA, w)
		&"arana_encendida", &"vuelo_de_falda", &"varillas", &"disco_rayado":
			return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, IDA, w)
		&"sopa_servida", &"sombreros", &"guardarropa":
			return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arco", 80.0)), IDA, w)
	if StringName(a.get("kind", "")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 100.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + V._flat(to)), dir, float(a.get("radius", 4.0)), 0.0, IDA, w)


# --- El agua que va y el agua que vuelve ---

static func _gira(dir: Vector3, grados: float) -> Vector3:
	return dir.rotated(Vector3.UP, deg_to_rad(grados))

static func _piso(p: Vector3) -> Vector3:
	var y := SpellVfx.floor_y(p + Vector3.UP * 2.0, 3.5)
	return p if is_nan(y) else Vector3(p.x, y, p.z)

## A los `t` segundos moja a quien esté adentro. `rumbo` dice para dónde lo corre según dónde esté parado; `ya` se comparte entre
## las piezas de una misma pasada, para que una ola pegue una sola vez.
static func _moja(e: Enemy, a: Dictionary, t: float, tinte: Color, centro: Vector3, mult: float, ya: Dictionary, dentro: Callable, rumbo: Callable) -> void:
	V._later(e, t, func() -> void:
		EnemyFx.burst(e, centro + Vector3.UP * 0.2, tinte, 8, 3.5)
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var p := c.world_position()
			if ya.has(c.uid) or absf(p.y - centro.y) > 2.5 or not dentro.call(V._flat(p)):
				continue
			ya[c.uid] = true
			_corre(e, a, c, mult, rumbo.call(V._flat(p)) as Vector3, tinte == IDA))

## Un golpe que empuja para donde va el agua y no para donde mira la criatura. La ida corre más de lo que lastima.
static func _corre(e: Enemy, a: Dictionary, c: Combatant, mult: float, rumbo: Vector3, ida: bool) -> void:
	if SpellArea.between(e.global_position, c.world_position(), false):
		return
	var h := EnemyAttacks.make_hit(e, a, c, mult)
	if rumbo != Vector3.ZERO:
		h.direction = rumbo.normalized()
	if ida:
		h.knockback = 7.0
	e.on_dealt(c.receive(h), c, a)

## Una tira de agua que nace en `at` y corre hacia `dir`, llevándose lo que encuentra para `rumbo`.
static func _tira(e: Enemy, a: Dictionary, t: float, tinte: Color, at: Vector3, dir: Vector3, largo: float, ancho: float, mult: float,
		ya := {}, rumbo := Vector3.ZERO) -> void:
	var o := V._flat(at)
	var l := C._lado(dir)
	var va := dir if rumbo == Vector3.ZERO else rumbo
	Telegraph.spawn(e, &"line", _piso(at), dir, largo, ancho, tinte, t, true)
	_moja(e, a, t, tinte, _piso(at + dir * largo * 0.5), mult, ya, func(p: Vector3) -> bool:
		var d := p - o
		return d.dot(dir) > -0.3 and d.dot(dir) < largo + 0.3 and absf(d.dot(l)) < ancho * 0.5 + 0.3,
		func(_p: Vector3) -> Vector3: return va)

## Un gajo con la punta en `at`. `sentido` 1 echa para afuera, -1 trae para adentro.
static func _gajo(e: Enemy, a: Dictionary, t: float, tinte: Color, at: Vector3, dir: Vector3, r: float, grados: float, mult: float,
		ya := {}, sentido := 1.0) -> void:
	var o := V._flat(at)
	Telegraph.spawn(e, &"cone", _piso(at), dir, r, grados, tinte, t, true)
	_moja(e, a, t, tinte, _piso(at + dir * r * 0.6), mult, ya, func(p: Vector3) -> bool:
		var d := p - o
		return d.length() < r + 0.3 and (d.length() < 0.4 or rad_to_deg(dir.angle_to(d)) < grados * 0.5 + 2.0),
		func(p: Vector3) -> Vector3: return (p - o) * sentido)

## Un charco redondo; corre hacia `rumbo`, o desde el centro si no se le dice.
static func _charco(e: Enemy, a: Dictionary, t: float, tinte: Color, at: Vector3, r: float, mult: float, ya := {}, rumbo := Vector3.ZERO) -> void:
	var o := V._flat(at)
	var suelo := _piso(at)
	Telegraph.spawn(e, &"circle", suelo, Vector3.FORWARD, r, 0.0, tinte, t, true)
	_moja(e, a, t, tinte, suelo, mult, ya, func(p: Vector3) -> bool: return p.distance_to(o) < r + 0.3,
		func(p: Vector3) -> Vector3: return p - o if rumbo == Vector3.ZERO else rumbo)

## Un aro de agua, hecho de doce tiras: `sentido` 1 se abre, -1 se cierra. En el medio no pasa nada.
static func _aro(e: Enemy, a: Dictionary, t: float, tinte: Color, at: Vector3, r0: float, r1: float, mult: float, sentido: float) -> void:
	var o := V._flat(at)
	var medio := (r0 + r1) * 0.5
	var largo := 2.0 * medio * tan(PI / 12.0)
	for k in 12:
		var d := _gira(Vector3.FORWARD, 30.0 * k)
		var l := C._lado(d)
		Telegraph.spawn(e, &"line", _piso(at + d * medio - l * largo * 0.5), l, largo, r1 - r0, tinte, t, true)
	_moja(e, a, t, tinte, _piso(at), mult, {}, func(p: Vector3) -> bool:
		return p.distance_to(o) > r0 - 0.2 and p.distance_to(o) < r1 + 0.3,
		func(p: Vector3) -> Vector3: return (p - o) * sentido)


# --- De cerca: lo que hace cada uno con el cuerpo que le tocó ---

## Araña de caireles: deja caer tres cristales a sus pies, el del medio al final y más adelante.
static func _caireles(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 3:
		_charco(e, a, 0.18 * k, VUELTA, o + _gira(dir, [48.0, -48.0, 0.0][k]) * [1.7, 1.7, 2.6][k], 0.85, 0.65)

## Pulpo candelabro: un cachetazo de cada lado y las dos manos juntas arriba de la mesa.
static func _cachetada_doble(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_tira(e, a, 0.0, VUELTA, o + dir * 1.5 - l * r * 0.5, l, r, 1.5, 0.6)
	_tira(e, a, 0.35, VUELTA, o + dir * 2.2 + l * r * 0.5, -l, r, 1.5, 0.6)
	_charco(e, a, 0.8, VUELTA, o + dir * 1.8, 1.3, 0.7)

## Cangrejo sopera: revuelve con el cucharón y lo trae para sí. El que estaba lejos queda cerca.
static func _cucharon(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_gajo(e, a, 0.0, VUELTA, o, dir, r, 120.0, 0.6, {}, -1.0)
	_charco(e, a, 0.4, VUELTA, o + dir * 0.9, 1.4, 0.8)

## Raya alfombra: se sacude de una punta a la otra. La sacudida llega tarde al borde.
static func _sacudida(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 3:
		_tira(e, a, 0.16 * k, VUELTA, o + dir * (0.8 + 1.0 * k) - l * r * 0.5, l, r, 0.95, 0.55, {}, dir)

## Morena cortina: asoma entre los pliegues, muerde y se vuelve a guardar. Muerde de nuevo al irse, más corto.
static func _asomada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_tira(e, a, 0.0, VUELTA, o, dir, r, 0.9, 0.9)
	_tira(e, a, 0.45, VUELTA, o, dir, r * 0.55, 1.5, 0.6, {}, -dir)

## Lacayo percha: engancha de la ropa, tira para sí y recién ahí pega con el palo.
static func _gancho(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_tira(e, a, 0.0, IDA, o, dir, r, 1.0, MOJA, {}, -dir)
	_gajo(e, a, 0.4, VUELTA, o, dir, 2.2, 130.0, 0.9)

## Caballito trono: se sienta de golpe. Los apoyabrazos caen un instante después.
static func _asiento_real(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	_charco(e, a, 0.0, VUELTA, o, 1.6, 0.9)
	var l := C._lado(dir)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_tira(e, a, 0.35, VUELTA, o + l * s * 0.65, dir, 3.2, 0.8, 0.7, ya)

## Langosta clavecín: un acorde con cada pinza, el grave abierto y el agudo cerrado.
static func _dos_acordes(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for s in 2:
		var ya := {}
		for k in 3:
			_charco(e, a, 0.4 * s, VUELTA, o + _gira(dir, (18.0 + 26.0 * k) * (-1.0 if s == 0 else 1.0)) * (2.9 - 0.5 * s), 0.62, 0.8, ya)

## Chelo espada: estira el arco, y al volver raspa con el filo por los dos lados del mismo tajo.
static func _estocada_afinada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_tira(e, a, 0.0, VUELTA, o, dir, r, 0.7, 1.0)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_tira(e, a, 0.4, VUELTA, o + dir * r + l * s * 0.9, -dir, r - 0.8, 0.6, 0.6, ya)

## Medusa miriñaque: infla la enagua y corre a todos; los flecos vuelven pegados a la pierna.
static func _enagua(e: Enemy, a: Dictionary, o: Vector3, r: float) -> void:
	_charco(e, a, 0.0, VUELTA, o, r * 0.6, 0.7)
	_aro(e, a, 0.4, VUELTA, o, r * 0.6, r, 0.6, -1.0)

## Pez abanico: cinco varillas que caen una tras otra, rapidísimo, de derecha a izquierda.
static func _abanicazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 5:
		_gajo(e, a, 0.07 * k, VUELTA, o, _gira(dir, -56.0 + 28.0 * k), r, 26.0, 0.9, ya)

## Tortuga mesa servida: empuja con el canto de la mesa y se le caen los cubiertos en fila.
static func _cubiertos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_tira(e, a, 0.0, VUELTA, o + dir * 1.6 - l * 1.5, l, 3.0, 1.1, 0.8, {}, dir)
	for k in 4: # tenedor, cuchillo, cuchara y el que nadie sabe para qué es
		_tira(e, a, 0.35 + 0.1 * k, VUELTA, o + l * (k - 1.5) * 0.85, dir, r, 0.3, 0.35)

## Lenguado espejo: cae de panza y el golpe sale repetido del otro lado, donde nadie está mirando.
static func _panzazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_charco(e, a, 0.0, VUELTA, o + dir * 1.6, r * 0.5, 0.9)
	_charco(e, a, 0.3, VUELTA, o - dir * 1.6, r * 0.5, 0.9)

## Pareja de vals: media vuelta pega uno, media vuelta pega la otra; al cerrar quedan mirándolo.
static func _media_vuelta(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		_gajo(e, a, 0.28 * k, VUELTA, o, _gira(dir, 120.0 * k), r, 118.0, 0.75)

## Nautilo gramófono: baja la púa donde cae y la hace saltar dos surcos.
static func _pua(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		_charco(e, a, 0.2 * k * k, VUELTA, o + dir * (1.1 + (r - 1.4) * k * 0.5), 0.55 + 0.15 * k, 0.6)

## Copa anémona: se inclina, derrama y deja el piso con vino un rato largo.
static func _derrame(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_tira(e, a, 0.0, VUELTA, o, dir, r, 1.1, 0.8)
	for k in 2:
		C._area(e, a, _piso(o + dir * r * (0.5 + 0.5 * k)), 0.25 + 0.2 * k, 0.15, {"radius": 1.1, "linger": 2.2, "tick": 0.7, "knockback": 0.0})

## Morsa mayordomo: se inclina ante el invitado con los dos colmillos por delante. Al enderezarse, el codo.
static func _reverencia(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_tira(e, a, 0.0, VUELTA, o + l * s * 0.55, dir, r, 0.55, 1.0, ya)
	_gajo(e, a, 0.6, VUELTA, o, l, r * 0.8, 100.0, 0.7)

## Globo polvera: se infla en tres respiros, cada uno más ancho. Hay que irse yendo.
static func _empolvada(e: Enemy, a: Dictionary, o: Vector3, r: float) -> void:
	for k in 3:
		_charco(e, a, 0.3 * k, VUELTA, o, r * (0.45 + 0.275 * k), 0.45)

## Biombo caminante: cierra las dos hojas sobre el que está en el medio, como un libro.
static func _portazo_doble(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			_tira(e, a, 0.15 * k, VUELTA, o, _gira(dir, (75.0 - 34.0 * k) * s), r, 0.7, 0.5, ya)

## Armario ballenato: abre las dos puertas de un golpe, y al que quedó en el medio lo traga.
static func _puertas_abiertas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_gajo(e, a, 0.0, VUELTA, o, _gira(dir, 62.0 * s), r * 0.8, 76.0, 0.8, ya)
	_tira(e, a, 0.45, VUELTA, o + dir * r, -dir, r, 1.8, 1.0)


# --- Los grandes: ida y vuelta ---

## Araña encendida: ocho rayos salen de los brazos; vuelven por los huecos, así que conviene cruzar en el medio.
static func _arana_encendida(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ida := {}
	var vuelta := {}
	for k in 8:
		_tira(e, a, 0.5, IDA, o, _gira(dir, 45.0 * k), r, 0.8, MOJA, ida)
		var d := _gira(dir, 22.5 + 45.0 * k)
		_tira(e, a, 1.4, VUELTA, o + d * r, -d, r - 1.0, 1.1, 0.95, vuelta)

## Seis velas: las planta en ronda y después las llama de a una. Cada una vuelve derecho a su brazo.
static func _seis_velas(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	for k in 6:
		var p := at + _gira(Vector3.FORWARD, 60.0 * k) * 3.2
		_charco(e, a, 0.4 + 0.06 * k, IDA, p, 0.9, MOJA)
		var trae := V._flat(o - p)
		_tira(e, a, 1.3 + 0.22 * k, VUELTA, p, trae.normalized(), trae.length(), 0.75, 0.6)

## Sopa servida: vuelca todo para adelante y lo sorbe de lejos a cerca, por franjas. Contra la sopera queda seco.
static func _sopa_servida(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_gajo(e, a, 0.5, IDA, o, dir, r, 80.0, MOJA)
	var l := C._lado(dir)
	for k in 4:
		var lejos := r * (0.94 - 0.2 * k)
		_tira(e, a, 1.4 + 0.3 * k, VUELTA, o + dir * lejos - l * lejos * 0.8, l, lejos * 1.6, r * 0.17, 0.7, {}, -dir)

## Alfombra: se desenrolla en cinco paños hasta el fondo y se enrolla más ancha, llevándose a quien se quedó arriba.
static func _alfombra_larga(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ida := {}
	var vuelta := {}
	var paso := r / 5.0
	for k in 5:
		_tira(e, a, 0.35 + 0.1 * k, IDA, o + dir * paso * k, dir, paso, 2.0, MOJA, ida)
		_tira(e, a, 1.35 + 0.16 * k, VUELTA, o + dir * (r - paso * k), -dir, paso, 3.2, 1.0, vuelta)

## Telón: las dos mitades se cierran sobre el blanco y se vuelven a abrir desde el medio. Primero salir al costado; después, entrar.
static func _telon(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 3:
		var ida := {}
		var vuelta := {}
		for s: float in [-1.0, 1.0]:
			var cierra := at + l * s * (4.6 - 1.5 * k) - dir * 3.5
			_tira(e, a, 0.4 + 0.22 * k, IDA, cierra, dir, 7.0, 1.4, MOJA, ida, -l * s)
			var abre := at + l * s * (0.8 + 1.7 * k) - dir * 3.5
			_tira(e, a, 1.55 + 0.25 * k, VUELTA, abre, dir, 7.0, 1.6, 0.8, vuelta, l * s)

## Sombreros: tres galeras salen en abanico y vuelven dando la curva por afuera.
static func _sombreros(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		var ida := {}
		var vuelta := {}
		var d := _gira(dir, 30.0 * (k - 1))
		var curva := C._lado(d) * (1.0 if k != 0 else -1.0)
		for j in 5:
			var f := (j + 1) / 5.0
			_charco(e, a, 0.35 + 0.09 * j + 0.15 * k, IDA, o + d * r * f, 0.6, MOJA, ida, d)
			_charco(e, a, 1.2 + 0.14 * j + 0.15 * k, VUELTA, o + d * r * (1.05 - f) + curva * sin(f * PI) * 2.6, 0.95, 0.75, vuelta, -d)

## Cortejo: la espiral se abre desde los pies del blanco y se vuelve a enroscar para el otro lado.
static func _cortejo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var ida := {}
	for k in 9:
		_charco(e, a, 0.35 + 0.08 * k, IDA, at + _gira(dir, 50.0 * k) * (0.6 + 0.5 * k), 0.85, MOJA, ida)
	for k in 9:
		_charco(e, a, 1.5 + 0.13 * k, VUELTA, at + _gira(dir, 400.0 + 50.0 * k) * (4.6 - 0.5 * k), 1.1, 0.7)

## Escala: siete teclas blancas suben de izquierda a derecha; las seis negras bajan por las rendijas.
static func _escala(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 7:
		_tira(e, a, 0.3 + 0.12 * k, IDA, o + dir * 1.2 + l * (k - 3.0) * 1.35, dir, 8.6, 0.9, MOJA, {}, l)
	for k in 6:
		_tira(e, a, 1.5 + 0.18 * k, VUELTA, o + dir * 1.2 + l * (2.5 - k) * 1.35, dir, 7.4, 0.85, 0.75, {}, -l)

## Arco: pasa de derecha a izquierda por lejos y vuelve de izquierda a derecha por cerca. Nunca por el mismo lugar.
static func _arco_y_vuelta(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var ida := {}
	var vuelta := {}
	for k in 7:
		_gajo(e, a, 0.35 + 0.09 * k, IDA, o + dir * 3.4, _gira(dir, 66.0 - 22.0 * k), 6.2, 21.0, MOJA, ida)
		var d := _gira(dir, -66.0 + 22.0 * k)
		_tira(e, a, 1.35 + 0.12 * k, VUELTA, o + d * 0.8, d, 4.2, 1.5, 1.0, vuelta, _gira(d, 90.0))

## Falda: tres volados que se abren y los mismos tres que se cierran. Hay que saltar para adentro cuando cambia el color.
static func _vuelo_de_falda(e: Enemy, a: Dictionary, o: Vector3) -> void:
	for k in 3:
		_aro(e, a, 0.35 + 0.22 * k, IDA, o, 1.4 + 2.2 * k, 3.4 + 2.2 * k, MOJA, 1.0)
		_aro(e, a, 1.5 + 0.35 * k, VUELTA, o, 5.6 - 2.1 * k, 7.6 - 2.1 * k, 0.75, -1.0)

## Varillas: el abanico se abre en redondo, una varilla por vez, y se cierra de las dos puntas hacia la primera.
static func _varillas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ida := {}
	var vuelta := {}
	for k in 9:
		_gajo(e, a, 0.3 + 0.07 * k, IDA, o, _gira(dir, 40.0 * k), r, 30.0, MOJA, ida)
	for k in 5:
		for s: float in ([-1.0, 1.0] if k < 4 else [0.0]):
			_gajo(e, a, 1.3 + 0.2 * k, VUELTA, o, _gira(dir, (160.0 - 40.0 * k) * s), r, 38.0, 0.9, vuelta)

## Mantelazo: vuelan seis platos para cualquier lado; el mantel, que estaba abajo de todos, vuelve de un solo tirón.
static func _mantelazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 6:
		_charco(e, a, 0.35 + 0.07 * k, IDA, o + dir * r * [0.3, 0.55, 0.8, 0.4, 0.65, 0.92][k] + l * [-2.4, 1.1, -1.4, 2.6, -2.8, 1.9][k], 1.0, MOJA)
	var ya := {}
	_tira(e, a, 1.5, VUELTA, o + dir * r, -dir, r, 3.4, 1.0, ya)
	for s: float in [-1.0, 1.0]: # los flecos llegan tarde
		_tira(e, a, 1.85, VUELTA, o + dir * r + l * s * 2.6, -dir, r, 1.0, 0.6, ya)

## Reflejo: tres manchas a un lado del blanco; a la vuelta caen en espejo, del otro. Donde pegó la ida es donde no pega.
static func _reflejo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	var ida := {}
	var vuelta := {}
	for k in 3:
		var alto := dir * (k - 1.0) * 2.7
		_charco(e, a, 0.5 + 0.1 * k, IDA, at + alto + l * (1.9 - absf(k - 1.0) * 0.5), 1.8, MOJA, ida, -l)
		_charco(e, a, 1.5 + 0.1 * k, VUELTA, at + alto - l * (1.9 - absf(k - 1.0) * 0.5), 2.1, 1.0, vuelta, l)

## Un, dos, tres: los dos giran alrededor del blanco, uno enfrente del otro. El uno pesa el doble. Y después al revés.
static func _un_dos_tres(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 12:
		var va := k < 6
		var fuerte := k % 3 == 0
		var ang := 30.0 * k if va else 345.0 - 30.0 * (k - 6)
		for s in 2:
			_charco(e, a, 0.35 + 0.24 * k + (0.3 if not va else 0.0), IDA if va else VUELTA, at + _gira(dir, ang + 180.0 * s) * (2.4 if va else 2.0),
				1.5 if fuerte else 0.95, MOJA if va else (0.9 if fuerte else 0.5))

## Disco rayado: la púa barre una vuelta entera; salta, y vuelve para atrás a los tirones.
static func _disco_rayado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 9:
		_gajo(e, a, 0.3 + 0.1 * k, IDA, o, _gira(dir, -40.0 * k), r, 36.0, MOJA)
	for k in 6: # de a dos surcos, con una pausa en el medio
		_gajo(e, a, 1.55 + 0.16 * k + 0.25 * floori(k / 2.0), VUELTA, o, _gira(dir, 40.0 + 60.0 * k), r, 56.0, 0.8)

## Brindis: dos copas vienen de los costados, chocan sobre el blanco y el vino salta para los cuatro rincones.
static func _brindis(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 3:
		var ida := {}
		for s: float in [-1.0, 1.0]:
			_charco(e, a, 0.35 + 0.2 * k, IDA, at + l * s * (4.8 - 1.4 * k), 1.1, MOJA, ida, -l * s)
	_charco(e, a, 1.25, VUELTA, at, 2.2, 1.0)
	var gotas := {}
	for k in 4:
		for j in 2:
			_charco(e, a, 1.7 + 0.2 * j, VUELTA, at + _gira(dir, 45.0 + 90.0 * k) * (3.1 + 1.8 * j), 1.15, 0.7, gotas)

## Bandeja: va por el medio, se queda girando en el fondo y vuelve partida en dos, por los costados.
static func _bandeja(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_tira(e, a, 0.45, IDA, o, dir, r, 1.5, MOJA)
	C._area(e, a, _piso(o + dir * r), 0.55, 0.3, {"radius": 1.6, "linger": 0.9, "tick": 0.45, "knockback": 0.0})
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_tira(e, a, 1.6, VUELTA, o + dir * r + l * s * 1.7, -dir, r, 1.5, 1.0, ya)

## Polvareda: tres filas de borlazos que avanzan, y vuelven trabadas, cada una por los huecos de la otra.
static func _polvareda(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for fila in 3:
		var ida := {}
		for k in 4:
			_charco(e, a, 0.35 + 0.18 * fila, IDA, o + dir * (2.4 + 2.5 * fila) + l * (k - 1.5) * 2.3, 0.9, MOJA, ida, dir)
		var vuelta := {}
		for k in 5:
			_charco(e, a, 1.4 + 0.32 * fila, VUELTA, o + dir * (8.6 - 2.5 * fila) + l * (k - 2.0) * 2.3, 1.05, 0.7, vuelta, -dir)

## Hojas: el biombo sale en zigzag y vuelve en el zigzag contrario. Quedan rombos, y adentro de un rombo no pasa nadie.
static func _hojas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for paso in 2:
		var s0 := 1.0 if paso == 0 else -1.0
		var ya := {}
		var p := o + dir * 1.0
		for k in 4:
			var q := o + dir * (3.6 + 2.6 * k) + l * s0 * (1.8 if k % 2 == 0 else 0.0)
			var d := V._flat(q - p)
			var t := 0.35 + 0.12 * k if paso == 0 else 1.9 - 0.16 * k
			_tira(e, a, t, IDA if paso == 0 else VUELTA, p, d.normalized(), d.length(), 1.0, MOJA if paso == 0 else 0.95, ya, dir if paso == 0 else -dir)
			p = q

## Guardarropa: primero aspira tres veces y arrima a todos; después devuelve lo que tenía colgado, con percha y todo.
static func _guardarropa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		_gajo(e, a, 0.35 + 0.35 * k, IDA, o, dir, r * (1.0 - 0.15 * k), 76.0, MOJA * 0.6, {}, -1.0)
	_charco(e, a, 1.75, VUELTA, o + dir * 1.8, 2.6, 1.1, {}, dir)
	for k in 5:
		_charco(e, a, 2.05 + 0.1 * k, VUELTA, o + _gira(dir, 52.0 - 26.0 * k) * (5.4 + 1.7 * (k % 2)), 1.25, 0.6)

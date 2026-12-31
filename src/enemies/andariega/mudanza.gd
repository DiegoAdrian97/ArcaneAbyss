extends RefCounted
## Los cuarenta golpes de los rezagados de La Andariega (Desierto de Cristal): dos por especie, uno de cerca con el cuerpo y uno
## grande que se muda, ninguno repetido. En data: "shape": &"mudanza", "fx": cuál. En los grandes la marca camina: mientras es de
## tiza está de paso y no pega; cuando se pone de color ladrillo es que se quedó, y ahí sí. No hay que escapar de donde está, sino
## de donde va a parar.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const TIZA := Color("fff1cc") ## está de paso: no pega
const LADRILLO := Color("e2532a") ## se quedó: pega

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"vuelta_de_plomada": _vuelta_de_plomada(e, a, o, dir, r)
		&"cabezazo_de_grua": _cabezazo_de_grua(e, a, o, dir, r)
		&"hocico_y_tierra": _hocico_y_tierra(e, a, o, dir, r)
		&"pella_sobre_pella": _pella_sobre_pella(e, a, o, dir)
		&"buche_de_canio": _buche_de_canio(e, a, o, dir, r)
		&"compas_cerrado": _compas_cerrado(e, a, o, dir, r)
		&"dos_espolones": _dos_espolones(e, a, o, dir, r)
		&"abrazo_de_puntales": _abrazo_de_puntales(e, a, o, dir, r)
		&"mazazo_y_rebote": _mazazo_y_rebote(e, a, o, dir, r)
		&"clavar_y_levantar": _clavar_y_levantar(e, a, o, dir, r)
		&"masticar_grueso": _masticar_grueso(e, a, o, dir, r)
		&"azada_que_vuelve": _azada_que_vuelve(e, a, o, dir, r)
		&"cachetada_hervida": _cachetada_hervida(e, a, o, dir, r)
		&"morder_y_sacudir": _morder_y_sacudir(e, a, o, dir)
		&"remo_de_nivel": _remo_de_nivel(e, a, o, dir, r)
		&"rodillazo": _rodillazo(e, a, o, dir, r)
		&"vaiven_y_agujas": _vaiven_y_agujas(e, a, o, dir, r)
		&"dos_baldazos": _dos_baldazos(e, a, o, dir, r)
		&"abrazo_espinoso": _abrazo_espinoso(e, a, o, r)
		&"ariete_de_punta": _ariete_de_punta(e, a, o, dir, r)
		&"balde_a_los_saltos": _balde_a_los_saltos(e, a, o, at)
		&"casa_a_cuestas": _casa_a_cuestas(e, a, o, dir, at)
		&"tejas_al_vuelo": _tejas_al_vuelo(e, a, at, dir)
		&"puerta_que_gira": _puerta_que_gira(e, a, at, dir)
		&"canio_por_canio": _canio_por_canio(e, a, o, dir, at)
		&"salto_a_escuadra": _salto_a_escuadra(e, a, o, dir, at)
		&"loteo_ajeno": _loteo_ajeno(e, a, at, dir)
		&"hiladas_corridas": _hiladas_corridas(e, a, o, dir)
		&"mandar_la_cuadrilla": _mandar_la_cuadrilla(e, a, o, dir, at)
		&"dos_montones": _dos_montones(e, a, at, dir)
		&"lo_fino_y_lo_grueso": _lo_fino_y_lo_grueso(e, a, at, dir)
		&"mezcla_que_duda": _mezcla_que_duda(e, a, o, dir, at)
		&"hervor_para_afuera": _hervor_para_afuera(e, a, at, dir)
		&"carcajada_de_cascotes": _carcajada_de_cascotes(e, a, o, dir, r)
		&"burbuja_en_el_tubo": _burbuja_en_el_tubo(e, a, at, dir)
		&"aplanar_la_cuadra": _aplanar_la_cuadra(e, a, o, dir)
		&"ovillo_que_rueda": _ovillo_que_rueda(e, a, at, dir)
		&"plato_por_plato": _plato_por_plato(e, a, at, dir)
		&"espinas_en_ronda": _espinas_en_ronda(e, a, o, dir)
		&"viga_a_los_tumbos": _viga_a_los_tumbos(e, a, o, dir, at)

## Aviso mientras prepara: de cerca, por dónde pega; de lejos, desde dónde sale a caminar la marca. Dónde para, se ve después.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	var at := V._clamped(e, a, o + V._flat(to))
	match StringName(a.fx):
		&"ariete_de_punta", &"clavar_y_levantar", &"azada_que_vuelve", &"cabezazo_de_grua", &"rodillazo", &"masticar_grueso":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"abrazo_espinoso", &"vuelta_de_plomada": return Telegraph.spawn(e, &"circle", o, dir, 1.7, 0.0, col, w)
		&"hocico_y_tierra", &"mazazo_y_rebote", &"pella_sobre_pella": return Telegraph.spawn(e, &"circle", o + dir * reach * 0.6, dir, 1.2, 0.0, col, w)
		&"balde_a_los_saltos", &"casa_a_cuestas", &"canio_por_canio", &"salto_a_escuadra", &"mezcla_que_duda", &"viga_a_los_tumbos", &"mandar_la_cuadrilla":
			return Telegraph.spawn(e, &"circle", o + dir * 1.4, dir, 1.3, 0.0, TIZA, w)
		&"hiladas_corridas", &"aplanar_la_cuadra":
			return Telegraph.spawn(e, &"line", o + dir * 1.6 - C._lado(dir) * 3.5, C._lado(dir), 7.0, 1.2, TIZA, w)
		&"espinas_en_ronda": return Telegraph.spawn(e, &"circle", o, dir, 2.4, 0.0, TIZA, w)
		&"carcajada_de_cascotes": return Telegraph.spawn(e, &"cone", o, dir, reach, 40.0, TIZA, w)
	if StringName(a.get("kind", "melee")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 90.0)), col, w)
	return Telegraph.spawn(e, &"circle", at, dir, 1.6, 0.0, TIZA, w)


# --- Marcas que caminan ---

## Una marca redonda que recorre `ruta` de a `paso` segundos por parada. En todas está de paso, menos en la última: ahí se pone
## color ladrillo, espera `queda` segundos y pega.
static func _camina(e: Enemy, a: Dictionary, nace: float, paso: float, ruta: Array[Vector3], r: float, mult: float, queda := 0.6,
		ya := {}, rumbo := Vector3.ZERO) -> void:
	var ultima := ruta.size() - 1
	for k in ultima:
		_huella(e, nace + paso * k, paso, ruta[k], r)
	var fin: Vector3 = ruta[ultima]
	V._later(e, nace + paso * ultima, func() -> void: R._charco(e, a, queda, LADRILLO, fin, r, mult, ya, rumbo))

static func _huella(e: Enemy, nace: float, dura: float, at: Vector3, r: float) -> void:
	var p := R._piso(at)
	V._later(e, nace, func() -> void: Telegraph.spawn(e, &"circle", p, Vector3.FORWARD, r, 0.0, TIZA, dura, true))

## Lo mismo con una pared: `ruta` son los puntos de arranque y `dirs` para dónde queda tendida en cada parada.
static func _camina_tira(e: Enemy, a: Dictionary, nace: float, paso: float, ruta: Array[Vector3], dirs: Array[Vector3], largo: float,
		ancho: float, mult: float, queda := 0.6, ya := {}, rumbo := Vector3.ZERO) -> void:
	var ultima := ruta.size() - 1
	for k in ultima:
		_raya(e, nace + paso * k, paso, ruta[k], dirs[k], largo, ancho)
	var fin: Vector3 = ruta[ultima]
	var va: Vector3 = dirs[ultima]
	V._later(e, nace + paso * ultima, func() -> void: R._tira(e, a, queda, LADRILLO, fin, va, largo, ancho, mult, ya, rumbo))

static func _raya(e: Enemy, nace: float, dura: float, at: Vector3, dir: Vector3, largo: float, ancho: float) -> void:
	var p := R._piso(at)
	V._later(e, nace, func() -> void: Telegraph.spawn(e, &"line", p, dir, largo, ancho, TIZA, dura, true))

## Lo mismo con un gajo que no se mueve de su punta: lo que camina es para dónde apunta.
static func _camina_gajo(e: Enemy, a: Dictionary, nace: float, paso: float, at: Vector3, dirs: Array[Vector3], r: float, arco: float,
		mult: float, queda := 0.6, ya := {}) -> void:
	var ultima := dirs.size() - 1
	var p := R._piso(at)
	for k in ultima:
		var d: Vector3 = dirs[k]
		V._later(e, nace + paso * k, func() -> void: Telegraph.spawn(e, &"cone", p, d, r, arco, TIZA, paso, true))
	var va: Vector3 = dirs[ultima]
	V._later(e, nace + paso * ultima, func() -> void: R._gajo(e, a, queda, LADRILLO, at, va, r, arco, mult, ya))

static func _mano() -> float:
	return 1.0 if randf() < 0.5 else -1.0


# --- De cerca ---

## Jerbo: patea para adelante en pleno giro. La plomada de la cola llega después y barre más lejos, todo alrededor.
static func _vuelta_de_plomada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, LADRILLO, o, dir, r * 0.7, 110.0, 0.7)
	R._aro(e, a, 0.28, LADRILLO, o, r * 0.62, r, 0.6, 1.0)

## Dromedario: barre el piso con el hocico, de un lado al otro, y levanta la cabeza justo adelante del pecho.
static func _cabezazo_de_grua(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	var s := _mano()
	for k in 3:
		R._tira(e, a, 0.12 * k, LADRILLO, o, R._gira(dir, (-32.0 + 32.0 * k) * s), r, 0.9, 0.5, ya)
	R._charco(e, a, 0.48, LADRILLO, o + dir * 1.6, 1.4, 0.95, {}, dir)

## Fénec: cae de hocico donde mirabas y después escarba. La tierra sale para atrás suyo, en tres puñados.
static func _hocico_y_tierra(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, LADRILLO, o + dir * 2.0, 1.1, 1.0)
	for k in 3:
		R._gajo(e, a, 0.24 + 0.14 * k, LADRILLO, o, R._gira(-dir, [-30.0, 30.0, 0.0][k]), r, 36.0, 0.35)

## Hornero: una pella, otra encima medio corrida, y la tercera aplasta las dos.
static func _pella_sobre_pella(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	R._charco(e, a, 0.0, LADRILLO, o + dir * 1.9, 0.75, 0.6)
	R._charco(e, a, 0.4, LADRILLO, o + dir * 2.1 + l * 0.7, 0.9, 0.6)
	R._charco(e, a, 0.8, LADRILLO, o + dir * 2.0 + l * 0.35, 1.5, 0.6)

## Lombriz: chupa todo lo que tiene enfrente y lo escupe por las dos bocas del caño, para los costados.
static func _buche_de_canio(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, LADRILLO, o, dir, r, 70.0, 0.5, {}, -1.0)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.42, LADRILLO, o + dir * 0.6, R._gira(dir, 48.0 * s), r * 0.9, 1.1, 0.8, ya)

## Saltamontes: cierra las tibias como un compás. Queda marcado un ángulo recto, y el vértice cae donde estabas.
static func _compas_cerrado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var v := o + dir * r * 0.75
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.0 if s < 0.0 else 0.24, LADRILLO, v, R._gira(-dir, 45.0 * s), r * 0.8, 0.6, 0.7, {}, R._gira(dir, 45.0 * s))
	R._charco(e, a, 0.48, LADRILLO, v, 0.8, 0.6)

## Tero: un espolón cruzado y después el otro. Quedan en equis, y en el cruce pegan los dos.
static func _dos_espolones(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 2:
		var s := 1.0 if k == 0 else -1.0
		R._tira(e, a, 0.4 * k, LADRILLO, o + l * s * 1.5, R._gira(dir, 32.0 * s), r, 0.7, 0.7, {}, -l * s)

## Muro: junta los puntales de los dos lados y, con lo que haya quedado en el medio, se deja caer de cara.
static func _abrazo_de_puntales(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.0, LADRILLO, o + dir * 1.8 + l * s * 2.4, -l * s, 1.7, 1.3, 0.55, {}, -l * s)
	R._tira(e, a, 0.5, LADRILLO, o + dir * 0.6, dir, r - 0.6, 2.1, 0.9)

## Capataz: el mazazo cae adelante, y el rebote sale de costado y barre de una punta a la otra.
static func _mazazo_y_rebote(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, LADRILLO, o + dir * r * 0.62, 1.7, 1.0)
	var ya := {}
	for k in 4:
		R._gajo(e, a, 0.38 + 0.06 * k, LADRILLO, o, R._gira(dir, 90.0 - 60.0 * k), r, 58.0, 0.65, ya)

## Peón: clava la pala derecho, y al levantarla vuela la arena para donde estaba mirando la hoja.
static func _clavar_y_levantar(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, LADRILLO, o, dir, r * 0.8, 0.6, 0.8)
	R._gajo(e, a, 0.42, LADRILLO, o + dir * r * 0.45, dir, r * 0.8, 74.0, 0.55)

## Zaranda: los dientes de arriba, los de abajo en los huecos, y otra vez los de arriba, medio cuerpo más allá.
static func _masticar_grueso(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 3:
		for j in (2 if k == 1 else 3):
			var x := (float(j) - (0.5 if k == 1 else 1.0)) * 0.9
			R._tira(e, a, 0.18 * k, LADRILLO, o + dir * (0.5 + 0.5 * k) + l * x, dir, r - 1.3, 0.42, 0.55)

## Batea: la azada cae lejos y vuelve arrastrando lo que agarre hasta los pies de la batea.
static func _azada_que_vuelve(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, LADRILLO, o + dir * (r - 0.7), 0.95, 0.75)
	var ya := {}
	for k in 3:
		R._tira(e, a, 0.2 + 0.12 * k, LADRILLO, o + dir * (r - 0.6 - k * 1.1), -dir, 1.2, 1.4, 0.6, ya, -dir)

## Cal: dos manoplas que se cruzan, y del choque salpican tres gotas que nadie apuntó.
static func _cachetada_hervida(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._gajo(e, a, 0.0, LADRILLO, o, R._gira(dir, 40.0 * s), r * 0.8, 74.0, 0.75, ya)
	for k in 3:
		R._charco(e, a, 0.42 + 0.06 * k, LADRILLO, o + R._gira(dir, -50.0 + 50.0 * k + randf_range(-14.0, 14.0)) * randf_range(1.8, r), 0.7, 0.45)

## Hiena: muerde y no suelta. Las sacudidas tiran para un costado, para el otro y otra vez.
static func _morder_y_sacudir(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	R._charco(e, a, 0.0, LADRILLO, o + dir * 1.7, 1.0, 0.7, {}, -dir)
	for k in 3:
		var s := 1.0 if k % 2 == 0 else -1.0
		R._tira(e, a, 0.18 + 0.18 * k, LADRILLO, o + dir * 1.5 - l * s * 1.2, l * s, 2.4, 1.2, 0.35, {}, l * s)

## Suricata: una punta de la regla, la otra, y la estocada con las dos manos.
static func _remo_de_nivel(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir) * _mano()
	R._gajo(e, a, 0.0, LADRILLO, o, (dir + l).normalized(), r * 0.8, 80.0, 0.55)
	R._gajo(e, a, 0.24, LADRILLO, o, (dir - l).normalized(), r * 0.8, 80.0, 0.55)
	R._tira(e, a, 0.45, LADRILLO, o + dir * 0.4, dir, r, 0.5, 0.75)

## Hormiguero: el rodillo cae y sigue andando. Aplasta una sola vez, pero en cada vuelta un poco más allá.
static func _rodillazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ya := {}
	for k in 4:
		R._tira(e, a, 0.15 * k, LADRILLO, o + dir * (1.1 + (r - 1.5) / 3.0 * k) - l * 1.0, l, 2.0, 0.95, 1.0, ya, dir)

## Mecedora: los patines pisan atrás, y con la vuelta vienen las dos agujas de tejer, bien juntas.
static func _vaiven_y_agujas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, LADRILLO, o - dir * 0.8, 1.5, 0.7)
	var l := C._lado(dir)
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.24 if s < 0.0 else 0.46, LADRILLO, o + l * s * 0.45, dir, r, 0.45, 0.65)

## Fuente: el primer baldazo llega lejos y angosto; el segundo es lo que quedaba en el plato, corto y para todos lados.
static func _dos_baldazos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, LADRILLO, o, dir, r, 48.0, 0.8)
	R._gajo(e, a, 0.46, LADRILLO, o, dir, r * 0.62, 170.0, 0.6)

## Cardón: abraza y trae; cuando suelta, las espinas salen para afuera y pinchan al que se había quedado lejos.
static func _abrazo_espinoso(e: Enemy, a: Dictionary, o: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, LADRILLO, o, -e.global_basis.z, r, 150.0, 0.45, {}, -1.0)
	R._aro(e, a, 0.46, LADRILLO, o, 1.3, r, 0.75, 1.0)

## Termita: embiste de punta y pasa de largo. Muerde del otro lado, donde creías que ya había terminado.
static func _ariete_de_punta(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, LADRILLO, o, dir, r, 0.8, 0.9, {}, dir)
	R._charco(e, a, 0.36, LADRILLO, o + dir * (r + 0.7), 1.1, 0.65, {}, -dir)


# --- De lejos: la marca se muda ---

## Jerbo: el agua va a los saltos, cada uno más largo que el anterior. Donde cae el último se vuelca, y salpica cuatro gotas.
static func _balde_a_los_saltos(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	var va := V._flat(at - o)
	_camina(e, a, 0.0, 0.3, [o + va * 0.14, o + va * 0.34, o + va * 0.62, at], 1.5, 1.0)
	for k in 4:
		var d := R._gira(Vector3.FORWARD, 45.0 + 90.0 * k)
		_camina(e, a, 1.5, 0.22, [at + d * 1.4, at + d * 2.8], 0.7, 0.4, 0.5)

## Dromedario: una casa entera cruza la calle en cuatro mudanzas. Otra más chica la sigue y se planta a mitad de camino.
static func _casa_a_cuestas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var va := V._flat(at - o)
	var cerca := o - dir * 1.7
	var chica := o - dir * 1.1 + C._lado(dir) * 2.4 * _mano()
	_camina_tira(e, a, 0.0, 0.34, [cerca + va * 0.25, cerca + va * 0.5, cerca + va * 0.75, cerca + va], [dir, dir, dir, dir], 3.4, 3.4, 1.0, 0.7)
	_camina_tira(e, a, 0.5, 0.34, [chica + va * 0.2, chica + va * 0.4, chica + va * 0.6], [dir, dir, dir], 2.2, 2.2, 0.7, 0.7)

## Fénec: seis tejas salen en caracol. Cada una afloja un paso después que la anterior y más lejos del medio.
static func _tejas_al_vuelo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	for k in 6:
		var ruta: Array[Vector3] = []
		for j in 2 + k / 2:
			ruta.append(at + R._gira(dir, (60.0 * k + 42.0 * j) * s) * (0.5 + 1.15 * j))
		_camina(e, a, 0.08 * k, 0.26, ruta, 0.85, 0.65, 0.5)

## Hornero: la puerta del horno da vueltas alrededor de donde estás. Para una vez, quema, y desde ahí sale a buscar otra pared.
static func _puerta_que_gira(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	var desde := randf_range(0.0, 360.0)
	for v in 2:
		var dirs: Array[Vector3] = []
		for k in 4:
			dirs.append(R._gira(dir, desde + (62.0 * k + 250.0 * v) * s))
		_camina_gajo(e, a, 1.35 * v, 0.22, at, dirs, 4.6, 96.0, 0.85)

## Lombriz: un caño atrás del otro, doblando en cada junta. El último se enrosca y cierra una U alrededor de donde estabas.
static func _canio_por_canio(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	var largo := maxf(V._flat(at - o).length(), 4.0) / 3.0
	for k in 3: # de paso: el tramo que ya está enterrado
		_raya(e, 0.26 * k, 0.3, o + dir * largo * k + l * (0.8 if k % 2 == 0 else -0.8), dir, largo, 1.1)
	var ya := {}
	var lados := {0.8: dir, 1.0: l, 1.2: -dir}
	for t: float in lados:
		var d: Vector3 = lados[t]
		var codo := at - dir * 2.0 - l * 2.0 if t < 0.9 else (at + dir * 2.0 - l * 2.0 if t < 1.1 else at + dir * 2.0 + l * 2.0)
		V._later(e, t, func() -> void: R._tira(e, a, 0.7, LADRILLO, codo, d, 4.0, 1.2, 0.85, ya))

## Saltamontes: avanza derecho, dobla en ángulo recto y vuelve a doblar. Al caer deja apoyada la escuadra entera.
static func _salto_a_escuadra(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	var va := V._flat(at - o)
	for k in 3:
		_huella(e, 0.28 * k, 0.28, [o + va * 0.45 + l * 0.0, o + va * 0.45 + l * 3.2, at + l * 3.2][k], 1.1)
	V._later(e, 0.84, func() -> void:
		var ya := {}
		R._tira(e, a, 0.65, LADRILLO, at + l * 0.8 + dir * 0.8, -l, 5.0, 1.3, 0.95, ya)
		R._tira(e, a, 0.65, LADRILLO, at + l * 0.8 + dir * 0.8, -dir, 5.0, 1.3, 0.95, ya))

## Tero: cuatro estacas salen del medio a las esquinas. Cuando paran, lo que pega es el hilo que va de una a otra.
static func _loteo_ajeno(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var ya := {}
	var medio := 2.6
	for k in 4:
		var esquina := R._gira(dir, 45.0 + 90.0 * k) * medio * sqrt(2.0)
		for j in 3:
			_huella(e, 0.26 * j, 0.26, at + esquina * (0.2 + 0.3 * j), 0.5)
		V._later(e, 0.78, func() -> void:
			R._charco(e, a, 0.75, LADRILLO, at + esquina, 0.7, 0.6, ya)
			R._tira(e, a, 0.75, LADRILLO, at + esquina, R._gira(dir, 180.0 + 90.0 * k), medio * 2.0, 0.7, 0.9, ya))

## Muro: tres hiladas salen juntas y cada una se planta a otra distancia. Entre pared y pared hay lugar.
static func _hiladas_corridas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for h in 3:
		var ruta: Array[Vector3] = []
		var dirs: Array[Vector3] = []
		var corre := l * randf_range(-1.2, 1.2) - l * 4.0
		for k in 2 + h:
			ruta.append(o + dir * (1.6 + 2.6 * k) + corre)
			dirs.append(l)
		_camina_tira(e, a, 0.12 * h, 0.36, ruta, dirs, 8.0, 1.3, 0.85, 0.6, {}, dir)

## Capataz: manda cinco para adelante, en abanico, y los cierra alrededor tuyo. El último golpe es en el medio, y es de él.
static func _mandar_la_cuadrilla(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	for k in 5:
		var salida := R._gira(dir, -64.0 + 32.0 * k)
		var puesto := at + R._gira(dir, 72.0 * k) * 2.6
		var abierto := o + salida * 5.0
		_camina(e, a, 0.07 * k, 0.32, [o + salida * 2.2, abierto, abierto.lerp(puesto, 0.5), puesto], 1.25, 0.75)
	_camina(e, a, 1.5, 0.3, [at + dir * 1.6, at], 1.7, 1.0, 0.7)

## Peón: dos montones que se cruzan y crecen a cada palada. Paran en el lado contrario del que salieron.
static func _dos_montones(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for s: float in [-1.0, 1.0]:
		for k in 4:
			_huella(e, 0.28 * k, 0.28, at + l * s * (4.4 - 1.9 * k) + dir * s * 0.7, 0.6 + 0.32 * k)
		V._later(e, 1.12, func() -> void: R._charco(e, a, 0.6, LADRILLO, at - l * s * 3.0 + dir * s * 0.7, 2.0, 0.95, {}, -l * s))

## Zaranda: nueve piedritas corridas de lado, todas juntas, dos sacudones. Las finas se cuelan; las cuatro gruesas quedan arriba.
static func _lo_fino_y_lo_grueso(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	var gruesa := randi() % 2 # las esquinas o las del medio de cada lado
	for k in 9:
		if k == 4:
			continue
		var p := at + dir * ((k / 3 - 1) * 2.1) + l * ((k % 3 - 1) * 2.1)
		if k % 2 == gruesa:
			_huella(e, 0.0, 0.5, p - l * 1.0, 0.55)
			_huella(e, 0.5, 0.35, p + l * 1.0, 0.35)
		else:
			_camina(e, a, 0.0, 0.42, [p - l * 1.0, p + l * 1.0, p], 1.15, 0.8)
	_camina(e, a, 0.0, 0.42, [at - l * 1.0, at + l * 1.0, at], 0.9, 0.8)

## Batea: la mezcla avanza, se arrepiente, retrocede un paso y recién ahí se decide, de a dos.
static func _mezcla_que_duda(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var va := V._flat(at - o)
	var l := C._lado(dir)
	for k in 4:
		_huella(e, 0.3 * k, 0.34, o + va * [0.3, 0.6, 0.35, 0.35][k], 1.6 + 0.12 * k)
	for s: float in [-1.0, 1.0]:
		_camina(e, a, 1.2, 0.24, [o + va * 0.7 + l * s * 0.8, at + l * s * 1.3 + dir * s * 0.6], 1.9, 0.8, 0.55, {}, dir)

## Cal: seis burbujas corren para afuera y se quedan en el borde. La que revienta en el medio salió última.
static func _hervor_para_afuera(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 6:
		var d := R._gira(dir, 60.0 * k + 30.0)
		_camina(e, a, 0.0, 0.3, [at + d * 0.8, at + d * 2.1, at + d * 3.5], 1.15, 0.7, 0.55)
	_camina(e, a, 1.0, 0.35, [at + dir * 1.5, at - dir * 1.5, at], 1.5, 0.95, 0.55)

## Hiena: la risa va de un lado al otro, cada vez menos, hasta que se le corta. Pega donde se cortó y enfrente.
static func _carcajada_de_cascotes(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := _mano()
	var dirs: Array[Vector3] = []
	for g: float in [56.0, -48.0, 38.0, -28.0, 16.0]:
		dirs.append(R._gira(dir, g * s))
	_camina_gajo(e, a, 0.0, 0.2, o, dirs, r, 44.0, 1.0, 0.65)
	var espejo: Array[Vector3] = []
	for g: float in [-80.0, 80.0, -70.0]:
		espejo.append(R._gira(dir, g * s))
	_camina_gajo(e, a, 0.5, 0.2, o, espejo, r * 0.7, 40.0, 0.7, 0.55)

## Suricata: la burbuja corre por el tubo, se pasa, vuelve y se pasa menos. Donde se asienta, está a nivel; lo demás del tubo, después.
static func _burbuja_en_el_tubo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	var cae := randf_range(-1.6, 1.6)
	_raya(e, 0.0, 1.25, at - l * 4.5, l, 9.0, 0.5)
	_camina(e, a, 0.0, 0.25, [at - l * 4.0, at + l * 3.6, at - l * 2.6, at + l * 1.8, at + l * cae], 1.35, 1.0, 0.6)
	V._later(e, 1.75, func() -> void: # el tubo pega entero menos donde se asentó la burbuja
		var ya := {}
		R._tira(e, a, 0.6, LADRILLO, at + l * (cae + 1.5), l, 4.5 - cae - 1.5, 1.1, 0.6, ya)
		R._tira(e, a, 0.6, LADRILLO, at + l * (cae - 1.5), -l, 4.5 + cae - 1.5, 1.1, 0.6, ya))

## Hormiguero: el rodillo hace la cuadra entera, frena, y vuelve hasta la mitad para emparejar.
static func _aplanar_la_cuadra(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var ruta: Array[Vector3] = []
	var dirs: Array[Vector3] = []
	for k in 5:
		ruta.append(o + dir * (1.8 + 2.0 * k) - l * 2.6)
		dirs.append(l)
	_camina_tira(e, a, 0.0, 0.26, ruta, dirs, 5.2, 1.9, 1.0, 0.55, {}, dir)
	_camina_tira(e, a, 1.7, 0.26, [ruta[3], ruta[2]], [l, l], 5.2, 1.9, 0.8, 0.55, {}, -dir)

## Mecedora: el ovillo va y viene, cada vez más corto. Para donde se le acaba el hilo, y el hilo pega de punta a punta.
static func _ovillo_que_rueda(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var d := R._gira(dir, randf_range(-50.0, 50.0))
	_camina(e, a, 0.0, 0.26, [at - d * 4.2, at + d * 3.4, at - d * 2.4, at + d * 1.4], 1.2, 0.8)
	V._later(e, 0.78, func() -> void: R._tira(e, a, 1.0, LADRILLO, at - d * 4.2, d, 7.6, 0.45, 0.6))

## Fuente: tres platos en ronda y dos chorros que se persiguen de uno a otro. Paran en dos; el tercero queda seco.
static func _plato_por_plato(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	var paradas := 4 + randi() % 3
	for c in 2:
		var ruta: Array[Vector3] = []
		for k in paradas:
			ruta.append(at + R._gira(dir, 120.0 * (k + c) * s) * 2.0)
		_camina(e, a, 0.0, 0.24, ruta, 1.9, 0.95, 0.65)

## Cardón: seis espinas largas que giran con él, como las agujas de un reloj. Paran, pinchan, y entre una y otra se puede estar.
static func _espinas_en_ronda(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var s := _mano()
	var ya := {}
	for k in 6:
		var dirs: Array[Vector3] = []
		var ruta: Array[Vector3] = []
		for j in 4:
			dirs.append(R._gira(dir, 60.0 * k + 19.0 * j * s))
			ruta.append(o + dirs[j] * 1.0)
		_camina_tira(e, a, 0.0, 0.28, ruta, dirs, 6.6, 0.85, 0.9, 0.6, ya)

## Termita: la viga cae de punta y se va tumbando, una vez de largo y otra atravesada. Queda como cayó la última.
static func _viga_a_los_tumbos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	var va := V._flat(at - o)
	_camina_tira(e, a, 0.0, 0.32, [o + va * 0.1, o + va * 0.45 - l * 2.4, o + va * 0.55, at - l * 2.8], [dir, l, dir, l], 5.6, 1.2, 1.0, 0.65)
	V._later(e, 1.4, func() -> void: R._charco(e, a, 0.6, LADRILLO, at + l * 2.8, 1.5, 0.6))

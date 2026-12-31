extends RefCounted
## Los cuarenta golpes de las criaturas de La Kermés de la Última Rifa (Pantano de las Almas): dos por especie, uno de cerca con el
## cuerpo y uno grande, ninguno repetido. En data: "shape": &"estatuas", "fx": cuál. Los grandes juegan a las estatuas. Marca azul:
## la música para, y al que se quedó quieto no le pega. Marca naranja: la música sigue, y al que se está moviendo no le pega.
## La marca frutilla no juega: ésa hay que esquivarla.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado y dónde está el blanco
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const FIJA := Color("ff4d78") ## pega siempre
const QUIETA := Color("5fa8ff") ## la música para: el quieto se salva
const SUENA := Color("ffb13d") ## la música sigue: el que se mueve se salva
const HUECO := Color("7cffc8") ## por acá no pasa nada
const MIDE := 0.16 ## segundos antes del golpe en que se mira quién se mueve

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"dos_manos_dos_patas": _dos_manos_dos_patas(e, a, o, dir, r)
		&"caida_y_picotazo": _caida_y_picotazo(e, a, o, dir, r)
		&"panzazo_y_rebote": _panzazo_y_rebote(e, a, o, dir)
		&"abrazo_pegajoso": _abrazo_pegajoso(e, a, o, dir, r)
		&"doble_mordisco_de_tapa": _doble_mordisco_de_tapa(e, a, o, dir, r)
		&"cabezazo_de_caja": _cabezazo_de_caja(e, a, o, dir, r)
		&"estacazo_y_baston": _estacazo_y_baston(e, a, o, dir, r)
		&"sillas_al_vuelo": _sillas_al_vuelo(e, a, o, dir, r)
		&"topetazo_con_rebote": _topetazo_con_rebote(e, a, o, dir, r)
		&"rueda_de_canto": _rueda_de_canto(e, a, o, dir, r)
		&"cabezazo_y_cachete": _cabezazo_y_cachete(e, a, o, dir, r)
		&"dos_chapuzones": _dos_chapuzones(e, a, o, dir)
		&"lengua_con_ficha": _lengua_con_ficha(e, a, o, dir, r)
		&"coletazo_de_vagones": _coletazo_de_vagones(e, a, o, dir, r)
		&"mazazo_en_la_base": _mazazo_en_la_base(e, a, o, dir)
		&"mordida_electrica": _mordida_electrica(e, a, o, dir, r)
		&"caer_de_cara": _caer_de_cara(e, a, o, dir, r)
		&"tres_platillazos": _tres_platillazos(e, a, o, dir, r)
		&"pedir_upa": _pedir_upa(e, a, o, dir)
		&"cinta_y_tapa": _cinta_y_tapa(e, a, o, dir, r)
		&"carrera_de_calesita": _carrera_de_calesita(e, a, at, dir)
		&"tres_filas_de_patos": _tres_filas_de_patos(e, a, at, dir)
		&"pinchadura": _pinchadura(e, a, o, dir, at)
		&"hilos_de_azucar": _hilos_de_azucar(e, a, at, dir)
		&"ultimo_grano": _ultimo_grano(e, a, at)
		&"cajita_de_musica": _cajita_de_musica(e, a, at)
		&"cuatro_zancadas": _cuatro_zancadas(e, a, o, dir, at)
		&"vuelta_completa": _vuelta_completa(e, a, at, dir)
		&"pista_libre": _pista_libre(e, a, o, dir, at)
		&"siempre_el_trece": _siempre_el_trece(e, a, at, dir, locked)
		&"comparsa": _comparsa(e, a, at, dir)
		&"bolsa_pinchada": _bolsa_pinchada(e, a, o, dir, r, locked)
		&"embocar_la_ficha": _embocar_la_ficha(e, a, at, dir)
		&"ocho_sin_via": _ocho_sin_via(e, a, at, dir)
		&"medidor_de_fuerza": _medidor_de_fuerza(e, a, at)
		&"luces_en_serie": _luces_en_serie(e, a, o, dir, r)
		&"tres_fotos": _tres_fotos(e, a, r, locked)
		&"onda_de_platillos": _onda_de_platillos(e, a, o)
		&"abrazo_de_oso": _abrazo_de_oso(e, a, at)
		&"abrir_el_premio": _abrir_el_premio(e, a, o, dir)

## Aviso mientras prepara. De cerca, por dónde pega; de lejos, dónde se va a armar el juego.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	match StringName(a.fx):
		&"caer_de_cara":
			for p in _agujeros(o, dir):
				Telegraph.spawn(e, &"circle", R._piso(p), dir, 0.55, 0.0, HUECO, w)
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"cabezazo_de_caja", &"topetazo_con_rebote", &"rueda_de_canto", &"lengua_con_ficha", &"mordida_electrica":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"caida_y_picotazo": return Telegraph.spawn(e, &"line", o - C._lado(dir) * 2.4, C._lado(dir), 4.8, 1.3, col, w)
		&"panzazo_y_rebote", &"estacazo_y_baston", &"dos_chapuzones", &"mazazo_en_la_base", &"tres_platillazos", &"cabezazo_y_cachete":
			return Telegraph.spawn(e, &"circle", o + dir * 1.8, dir, 1.4, 0.0, col, w)
		&"pedir_upa": return Telegraph.spawn(e, &"circle", o + dir * 0.6, dir, 1.7, 0.0, col, w)
		&"sillas_al_vuelo": return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, col, w)
		&"pinchadura", &"luces_en_serie", &"cuatro_zancadas", &"pista_libre":
			return Telegraph.spawn(e, &"line", o, dir, reach, 0.5, HUECO, w)
		&"tres_fotos", &"bolsa_pinchada": return Telegraph.spawn(e, &"cone", o, dir, reach, 60.0, HUECO, w)
		&"onda_de_platillos", &"abrir_el_premio": return Telegraph.spawn(e, &"circle", o, dir, 1.8, 0.0, HUECO, w)
	if StringName(a.get("kind", "melee")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 90.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + V._flat(to)), dir, 1.4, 0.0, HUECO, w)


# --- Las estatuas ---

## Mira quién se mueve justo antes de `t` y deja afuera del golpe al que hizo lo que pedía el color. Compara lugares y no botones,
## así vale igual para el compañero de la partida en red. Se llama antes que la marca que recibe este diccionario.
static func _juego(e: Enemy, t: float, tinte: Color) -> Dictionary:
	var ya := {}
	if tinte == FIJA:
		return ya
	var antes := {}
	V._later(e, maxf(t - MIDE, 0.0), func() -> void:
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			antes[c.uid] = c.world_position())
	V._later(e, maxf(t - 0.02, 0.01), func() -> void:
		for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
			var viejo: Vector3 = antes.get(c.uid, c.world_position())
			var anda := V._flat(c.world_position() - viejo).length() > MIDE * 1.2
			if anda == (tinte == SUENA):
				ya[c.uid] = true)
	return ya

## Un anillo suelto: el medio queda libre.
static func _anillo(e: Enemy, a: Dictionary, t: float, tinte: Color, at: Vector3, r0: float, r1: float, mult: float, ya: Dictionary) -> void:
	var medio := (r0 + r1) * 0.5
	var largo := 2.0 * medio * tan(PI / 12.0)
	var o := V._flat(at)
	for k in 12:
		var d := R._gira(Vector3.FORWARD, 30.0 * k)
		var l := C._lado(d)
		Telegraph.spawn(e, &"line", R._piso(at + d * medio - l * largo * 0.5), l, largo, r1 - r0, tinte, t, true)
	R._moja(e, a, t, tinte, R._piso(at), mult, ya, func(p: Vector3) -> bool: return p.distance_to(o) > r0 - 0.1 and p.distance_to(o) < r1 + 0.2,
		func(p: Vector3) -> Vector3: return p - o)

static func _mano() -> float:
	return 1.0 if randf() < 0.5 else -1.0

static func _uno_u_otro(n: int) -> Color:
	return QUIETA if n % 2 == 0 else SUENA


# --- De cerca ---

## Caballito: baja las dos manos adelante y, antes de que alguien se ponga vivo atrás, tira las dos patas.
static func _dos_manos_dos_patas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._charco(e, a, 0.0, FIJA, o + dir * 2.3 + C._lado(dir) * s * 0.7, 1.2, 0.8, ya, dir)
	R._gajo(e, a, 0.42, FIJA, o, -dir, r + 0.4, 62.0, 0.95)

## Pato: se cae de costado sobre el que está al lado y después vuelve parado, con el pico bien derecho.
static func _caida_y_picotazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.12, FIJA, o - C._lado(dir) * 2.4, C._lado(dir), 4.8, 1.3, 0.6)
	R._tira(e, a, 0.34, FIJA, o, dir, r, 0.7, 0.8, {}, dir)

## Globo: un panzazo que no duele tanto y empuja mucho, y otro donde caiga después de rebotar.
static func _panzazo_y_rebote(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	R._charco(e, a, 0.0, FIJA, o + dir * 1.7, 1.35, 0.6)
	R._charco(e, a, 0.46, FIJA, o + R._gira(dir, 40.0 * _mano()) * 3.0, 1.0, 0.7)

## Copo: cierra los brazos y trae. Una vez pegado, el que se queda quieto pierde: hay que forcejear.
static func _abrazo_pegajoso(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._gajo(e, a, 0.0, FIJA, o, R._gira(dir, 42.0 * s), r, 76.0, 0.45, ya, -1.0)
	R._charco(e, a, 0.62, SUENA, o + dir * 1.2, 2.1, 0.85, _juego(e, 0.62, SUENA))

## Pochoclera: un mordisco ancho con el techo y, cuando parece que ya está, uno angosto que llega más lejos.
static func _doble_mordisco_de_tapa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, FIJA, o, dir, r * 0.75, 116.0, 0.75)
	R._gajo(e, a, 0.34, FIJA, o, dir, r + 0.6, 44.0, 0.6, {}, -1.0)

## Payaso: el resorte lo estira entero, lo trae de vuelta y lo vuelve a tirar, más corto y más torcido.
static func _cabezazo_de_caja(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, FIJA, o, dir, r - 0.8, 0.7, 0.4, {}, dir)
	R._charco(e, a, 0.05, FIJA, o + dir * r, 0.85, 0.75)
	R._charco(e, a, 0.36, FIJA, o + R._gira(dir, 34.0 * _mano()) * (r - 1.6), 1.05, 0.65)

## Zancudo: clava un zanco lejos, en un lugar muy chico, y barre con el bastón todo lo que quedó en el medio.
static func _estacazo_y_baston(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := _mano()
	var ya := {}
	R._charco(e, a, 0.0, FIJA, o + dir * (r - 1.2), 0.7, 1.0)
	for k in 3:
		R._gajo(e, a, 0.36 + 0.09 * k, FIJA, o, R._gira(dir, (55.0 - 55.0 * k) * s), 3.0, 56.0, 0.6, ya)

## Pulpo: las sillas pasan volando a la altura de la cara. Abajo del techo no llegan, hasta que se caen todas juntas.
static func _sillas_al_vuelo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_anillo(e, a, 0.1, FIJA, o, 2.0, r, 0.85, {})
	for k in 6:
		R._charco(e, a, 0.72, FIJA, o + R._gira(dir, 60.0 * k) * 1.4, 0.62, 0.5)

## Autito: choca de frente, rebota contra el aire y sale para el costado que menos convenía.
static func _topetazo_con_rebote(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var va := R._gira(dir, 125.0 * _mano())
	R._tira(e, a, 0.0, FIJA, o, dir, r, 1.6, 0.85, {}, dir)
	R._tira(e, a, 0.4, FIJA, o + dir * (r - 0.6), va, r, 1.4, 0.6, {}, va)

## Ruleta: rueda de canto, tac, tac, tac, un número por vez, y al volver trae al que agarre.
static func _rueda_de_canto(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		R._tira(e, a, 0.1 * k, FIJA, o + dir * r / 3.0 * k, dir, r / 3.0, 0.8, 0.8, ya, C._lado(dir) * _mano())
	R._tira(e, a, 0.62, FIJA, o + dir * r, -dir, r - 0.8, 1.2, 0.5, {}, -dir)

## Cabezudo: deja caer la cabeza y después pega con un cachete y con el otro. La cabeza pesa más que él.
static func _cabezazo_y_cachete(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := _mano()
	R._charco(e, a, 0.0, FIJA, o + dir * 1.8, 1.45, 0.75)
	for k in 2:
		R._gajo(e, a, 0.3 + 0.22 * k, FIJA, o, R._gira(dir, 68.0 * s * (1.0 - 2.0 * k)), r - 0.3, 78.0, 0.5)

## Pez: pega contra el plástico dos veces. A la segunda la bolsa chorrea para las cuatro esquinas.
static func _dos_chapuzones(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	R._charco(e, a, 0.0, FIJA, o + dir * 1.4, 0.95, 0.6)
	R._charco(e, a, 0.36, FIJA, o + dir * 2.5, 1.25, 0.65)
	for k in 4:
		R._charco(e, a, 0.56, FIJA, o + dir * 2.5 + R._gira(dir, 45.0 + 90.0 * k) * 1.9, 0.5, 0.35)

## Sapo: la lengua va, se pega, y vuelve con lo que haya. Lo que vuelve pasa por la boca.
static func _lengua_con_ficha(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, FIJA, o + dir * 0.6, dir, r - 0.6, 0.55, 0.45, {}, -dir)
	R._charco(e, a, 0.46, FIJA, o + dir * 1.1, 1.0, 0.85)

## Gusano: frena de golpe y los cuatro vagones siguen de largo, cada uno más lejos que el de adelante.
static func _coletazo_de_vagones(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := _mano()
	var ya := {}
	for k in 4:
		R._charco(e, a, 0.11 * k, FIJA, o + R._gira(dir, (100.0 - 46.0 * k) * s) * lerpf(1.6, r - 0.5, k / 3.0), 1.1 - 0.08 * k, 0.9, ya,
			R._gira(dir, (10.0 - 46.0 * k) * s))

## Campanazo: le pega a su propia base y el golpe sube derecho por el piso, marca por marca, hasta la campana.
static func _mazazo_en_la_base(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	R._charco(e, a, 0.0, FIJA, o + dir * 1.4, 1.3, 1.0)
	for k in 4:
		R._tira(e, a, 0.2 + 0.1 * k, FIJA, o + dir * (2.7 + 0.8 * k), dir, 0.75, 0.8 + 0.5 * k, 0.4 + 0.08 * k, {}, dir)

## Guirnalda: muerde con el enchufe y la corriente se parte en dos después de vos.
static func _mordida_electrica(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, FIJA, o, dir, r - 1.0, 0.5, 0.7)
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.22, FIJA, o + dir * (r - 1.0), R._gira(dir, 50.0 * s), 2.2, 0.45, 0.45)
		R._charco(e, a, 0.4, FIJA, o + dir * (r - 1.0) + R._gira(dir, 50.0 * s) * 2.4, 0.7, 0.4)

## Cartel: se cae entero de cara. Pega en todos lados menos donde van las caras: los dos agujeros quedan marcados.
static func _caer_de_cara(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		for p in _agujeros(o, dir):
			if V._flat(c.world_position() - p).length() < 0.6:
				ya[c.uid] = true
	R._tira(e, a, 0.03, FIJA, o, dir, r, float(a.get("ancho", 3.4)), 1.15, ya, dir)

static func _agujeros(o: Vector3, dir: Vector3) -> Array[Vector3]:
	return [o + dir * 2.5 - C._lado(dir) * 0.85, o + dir * 2.5 + C._lado(dir) * 0.85]

## Mono: dos platillazos cortos en el mismo lugar y un tercero que suena: el anillo sale para todos lados.
static func _tres_platillazos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 2:
		R._charco(e, a, 0.22 * k, FIJA, o + dir * (1.3 + 0.4 * k), 0.85, 0.4)
	_anillo(e, a, 0.46, FIJA, o + dir * 0.4, 1.5, r, 0.75, {})

## Peluche: se sienta de golpe y cierra los brazos. No quiere lastimar: quiere que lo lleven.
static func _pedir_upa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	R._charco(e, a, 0.0, FIJA, o + dir * 0.6, 1.7, 0.7)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.36, FIJA, o + dir * 2.6 + l * 2.8 * s, -l * s, 2.8, 1.5, 0.75, ya, -l * s)

## Premio: las dos cintas se cruzan en equis, como en el paquete, y la tapa baja donde se cruzaron.
static func _cinta_y_tapa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var medio := o + dir * r * 0.55
	for k in 2:
		var va := R._gira(dir, 45.0 - 90.0 * k)
		R._tira(e, a, 0.2 * k, FIJA, medio - va * r * 0.6, va, r * 1.2, 0.8, 0.6, {}, va)
	R._charco(e, a, 0.5, FIJA, medio, 1.9, 0.95)


# --- De lejos: se juega ---

## Caballito: una vuelta entera de calesita alrededor tuyo. Los que van al paso de los caballos no se golpean; en el eje, sí.
static func _carrera_de_calesita(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	for k in 8:
		var t := 0.8 + 0.17 * k
		var d := R._gira(dir, (180.0 + 45.0 * k) * s)
		var l := C._lado(d)
		R._tira(e, a, t, SUENA, at + d * 3.6 - l * 1.7, l, 3.4, 2.6, 0.7, _juego(e, t, SUENA), l * s)
	R._charco(e, a, 1.5, FIJA, at, 1.7, 0.9)

## Pato: pasan tres filas, una para cada lado. Con los de la fila azul hay que hacerse el poste.
static func _tres_filas_de_patos(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	for fila in 3:
		var tinte := _uno_u_otro(fila)
		var va := l * (1.0 - 2.0 * (fila % 2))
		for k in 5:
			var t := 0.85 + 0.45 * fila + 0.09 * k
			R._charco(e, a, t, tinte, at + dir * 2.3 * (1 - fila) + va * (2.0 * k - 4.0), 1.15, 0.7, _juego(e, t, tinte), va)

## Globo: se suelta el nudo y sale en zigzag. Donde termina revienta, y al que no se asusta no le pasa nada.
static func _pinchadura(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	var desde := o
	for k in 5:
		var corre: float = [2.4, -2.4, 2.0, -1.6, 0.0][k]
		var hasta := o.lerp(at, (k + 1) / 5.0) + l * corre
		var va := V._flat(hasta - desde)
		R._tira(e, a, 0.6 + 0.14 * k, FIJA, desde, va.normalized(), va.length(), 0.8, 0.5, {}, va.normalized())
		desde = hasta
	R._charco(e, a, 1.75, QUIETA, at, 4.0, 1.0, _juego(e, 1.75, QUIETA))

## Copo: seis hilos en estrella y otros seis en el medio. Quedarse quieto en un hilo es quedarse pegado.
static func _hilos_de_azucar(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 2:
		var t := 0.9 + 0.55 * k
		var ya := _juego(e, t, SUENA)
		for j in 6:
			R._tira(e, a, t, SUENA, at, R._gira(dir, 60.0 * j + 30.0 * k), 6.0, 1.5, 0.75, ya)
	R._charco(e, a, 1.75, FIJA, at, 1.3, 0.6)

## Pochoclera: saltan doce, cada vez más seguido, y al final el que faltaba. Ese hace más ruido que otra cosa.
static func _ultimo_grano(e: Enemy, a: Dictionary, at: Vector3) -> void:
	for k in 12:
		R._charco(e, a, 0.5 + 0.09 * k + 0.35 * sqrt(k / 11.0), FIJA, at + Vector3.FORWARD.rotated(Vector3.UP, k * 2.4) * sqrt(k / 11.0) * 5.2, 0.85, 0.5)
	R._charco(e, a, 2.3, QUIETA, at, 5.0, 1.1, _juego(e, 2.3, QUIETA))

## Payaso: tres compases en el mismo redondel. Nunca se sabe cuál es el que para la música.
static func _cajita_de_musica(e: Enemy, a: Dictionary, at: Vector3) -> void:
	var para := randi() % 3
	for k in 3:
		V._later(e, 0.7 * k, func() -> void:
			var tinte := QUIETA if k == para else SUENA
			R._charco(e, a, 0.7, tinte, at, 4.6, 0.7, _juego(e, 0.7, tinte)))

## Zancudo: cuatro pisadas, una de cada lado, y con la última se inclina a mirar quién se movió.
static func _cuatro_zancadas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	for k in 4:
		R._charco(e, a, 0.6 + 0.32 * k, FIJA, o.lerp(at, (k + 1) / 4.0) + l * (1.3 - 2.6 * (k % 2)), 1.3, 0.75)
	R._charco(e, a, 2.0, QUIETA, at, 3.4, 0.8, _juego(e, 2.0, QUIETA))

## Pulpo: seis sillas caen en ronda, y en la segunda vuelta caen en los lugares que habían quedado.
static func _vuelta_completa(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	for k in 12:
		var t := 0.8 + 0.11 * k
		var tinte := _uno_u_otro(k / 6)
		R._charco(e, a, t, tinte, at + R._gira(dir, (60.0 * k + 30.0 * (k / 6)) * s) * 3.1, 1.6, 0.65, _juego(e, t, tinte))
	R._charco(e, a, 2.3, FIJA, at, 1.6, 0.8)

## Autito: tres pasadas, y rebota donde no hay baranda. La segunda frena si te ve frenar, la última te esquiva si corrés.
static func _pista_libre(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var s := _mano()
	var largo := V._flat(at - o).length() + 2.5
	var va := dir
	var desde := o
	for k in 3:
		var t := 0.7 + 0.5 * k
		var tinte: Color = [FIJA, QUIETA, SUENA][k]
		R._tira(e, a, t, tinte, desde, va, largo, 2.0 + 0.6 * k, 0.8, _juego(e, t, tinte), va)
		desde += va * largo
		va = R._gira(va, 145.0 * s)
		largo = 6.5

## Ruleta: seis gajos que van saliendo de a uno, azul, naranja, azul. Y cuando se terminan los números, sale el trece.
static func _siempre_el_trece(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3, locked: Vector3) -> void:
	var primero := randi() % 2
	var s := _mano()
	for k in 6:
		var t := 0.85 + 0.2 * k
		var tinte := _uno_u_otro(k + primero)
		R._gajo(e, a, t, tinte, at, R._gira(dir, 60.0 * k * s), 5.2, 60.0, 0.75, _juego(e, t, tinte))
	V._later(e, 1.9, func() -> void: R._charco(e, a, 0.75, FIJA, V._clamped(e, a, C._ahora(e, a, locked)), 1.3, 0.95))

## Cabezudo: pasa la comparsa de punta a punta, cuatro filas. Bailando se la cruza; parado, te llevan por delante.
static func _comparsa(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 4:
		var t := 0.75 + 0.3 * k
		R._tira(e, a, t, SUENA, at + dir * (2.4 * k - 3.6) - l * 4.2, l, 8.4, 2.0, 0.7, _juego(e, t, SUENA), dir)
	for s: float in [-1.0, 1.0]:
		R._charco(e, a, 1.95, FIJA, at + dir * 3.6 + l * 2.6 * s, 1.4, 0.7)

## Pez: la bolsa pierde por tres agujeros y después por los dos del medio. El último chorro busca al que chapotea.
static func _bolsa_pinchada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float, locked: Vector3) -> void:
	for k in 3:
		R._gajo(e, a, 0.6, FIJA, o, R._gira(dir, 38.0 * (k - 1)), r, 17.0, 0.65)
	for s: float in [-1.0, 1.0]:
		R._gajo(e, a, 1.1, FIJA, o, R._gira(dir, 19.0 * s), r, 17.0, 0.65)
	V._later(e, 1.0, func() -> void: R._charco(e, a, 0.8, QUIETA, V._clamped(e, a, C._ahora(e, a, locked)), 2.6, 0.8, _juego(e, 0.8, QUIETA)))

## Sapo: el tablero entero, nueve bocas de a tres. La del medio es la del sapo: si te ve quieto, cree que sos un adorno.
static func _embocar_la_ficha(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var orden := [0, 1, 2, 3, 5, 6, 7, 8]
	orden.shuffle()
	for n in 8:
		var k: int = orden[n]
		R._charco(e, a, 0.7 + 0.14 * n, FIJA, at + l * 2.7 * (k % 3 - 1) + dir * 2.7 * (k / 3 - 1), 1.1, 0.65)
	R._charco(e, a, 2.1, QUIETA, at, 2.2, 1.05, _juego(e, 2.1, QUIETA))

## Gusano: dibuja el ocho de la vía que ya no está. En el cruce se junta todo el tren, y hay que correr con él.
static func _ocho_sin_via(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 14:
		var w := TAU * k / 14.0
		R._charco(e, a, 0.6 + 0.1 * k, FIJA, at + l * sin(w) * 4.6 + dir * sin(w * 2.0) * 2.6, 0.95, 0.55)
	R._charco(e, a, 2.35, SUENA, at, 3.4, 1.0, _juego(e, 2.35, SUENA))

## Campanazo: la marca sube tres veces. Flojo, regular, y arriba de todo la campana, que te quiere ver duro.
static func _medidor_de_fuerza(e: Enemy, a: Dictionary, at: Vector3) -> void:
	R._charco(e, a, 0.8, FIJA, at, 1.7, 0.9)
	_anillo(e, a, 1.35, SUENA, at, 1.9, 3.7, 0.8, _juego(e, 1.35, SUENA))
	R._charco(e, a, 2.1, QUIETA, at, 5.6, 1.05, _juego(e, 2.1, QUIETA))

## Guirnalda: diez lamparitas en fila, una azul y una naranja. Al final se quema el fusible y saltan salteadas.
static func _luces_en_serie(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir) * _mano()
	for k in 10:
		var p := o + dir * (1.6 + (r - 1.0) / 9.0 * k) + l * sin(k * 0.9) * 1.6
		var t := 0.6 + 0.12 * k
		var tinte := _uno_u_otro(k)
		R._charco(e, a, t, tinte, p, 1.25, 0.6, _juego(e, t, tinte))
		if k % 3 == 1:
			R._charco(e, a, 2.3, FIJA, p, 1.6, 0.8)

## Cartel: tres fotos, y cada vez apunta de nuevo. Para salir en la foto hay que quedarse quieto; el que sale movido la paga.
static func _tres_fotos(e: Enemy, a: Dictionary, r: float, locked: Vector3) -> void:
	for k in 3:
		V._later(e, 0.7 * k, func() -> void:
			R._gajo(e, a, 0.66, QUIETA, e.global_position, V._dir(e, C._ahora(e, a, locked)), r, 66.0, 0.75, _juego(e, 0.66, QUIETA)))

## Mono: cuatro platillazos que se abren como la onda en el agua, uno azul y uno naranja.
static func _onda_de_platillos(e: Enemy, a: Dictionary, o: Vector3) -> void:
	var primero := randi() % 2
	for k in 4:
		var t := 0.65 + 0.36 * k
		var tinte := _uno_u_otro(k + primero)
		_anillo(e, a, t, tinte, o, 1.2 + 2.4 * k, 3.5 + 2.4 * k, 0.7, _juego(e, t, tinte))

## Peluche: el abrazo se va cerrando desde lejos. Cuando ya te agarró, el que no patalea se salva.
static func _abrazo_de_oso(e: Enemy, a: Dictionary, at: Vector3) -> void:
	_anillo(e, a, 0.8, FIJA, at, 4.6, 6.4, 0.6, {})
	_anillo(e, a, 1.3, FIJA, at, 2.6, 4.4, 0.7, {})
	R._charco(e, a, 1.95, QUIETA, at, 2.6, 1.1, _juego(e, 1.95, QUIETA))

## Premio: abre la tapa y sale lo que tiene adentro, que es nada. Cuatro cuartos, dos de cada color, que se cambian en cada compás.
static func _abrir_el_premio(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var primero := randi() % 2
	for k in 3:
		V._later(e, 0.8 * k, func() -> void:
			for j in 4:
				var tinte := _uno_u_otro(j + k + primero)
				R._gajo(e, a, 0.8, tinte, o, R._gira(dir, 45.0 + 90.0 * j), 9.0, 88.0, 0.75, _juego(e, 0.8, tinte)))
	R._charco(e, a, 1.2, FIJA, o, 2.4, 0.8)

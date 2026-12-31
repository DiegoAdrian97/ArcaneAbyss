extends RefCounted
## Los cuarenta golpes de los bienes del Alcázar Repartido (Archipiélago Celestial): dos por especie, uno de cerca y uno grande,
## ninguno repetido. En data: "shape": &"mitad", "fx": cuál. Acá nada está entero: primero aparecen dos marcas de tiza, separadas,
## que no lastiman, y el golpe es lo que queda en el medio cuando las dos mitades se juntan. La tiza dice entre dónde y dónde.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado y los charcos que quedan
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const TIZA := Color("f2d94e") ## la marca del partidor: avisa y no lastima
const JUNTA := Color("d8304a") ## lo que hay entre las dos mitades: pega

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"estocada_manca": _estocada_manca(e, a, o, dir, r)
		&"portazo_solo": _portazo_solo(e, a, o, dir, r)
		&"media_vuelta_llave": _media_vuelta_llave(e, a, o, dir, r)
		&"porcion": _porcion(e, a, o, dir, r)
		&"doblez": _doblez(e, a, o, dir, r)
		&"platillazo": _platillazo(e, a, o, dir, r)
		&"atropello_cojo": _atropello_cojo(e, a, o, dir)
		&"peldanos": _peldanos(e, a, o, dir, r)
		&"tablazos": _tablazos(e, a, o, dir, r)
		&"plantado": _plantado(e, a, o, dir, r)
		&"puas_alambre": _puas_alambre(e, a, o, dir, r)
		&"plegado": _plegado(e, a, o, dir, r)
		&"doblado": _doblado(e, a, o, dir, r)
		&"yugo": _yugo(e, a, o, dir, r)
		&"mudanza": _mudanza(e, a, o, dir)
		&"palmada_sola": _palmada_sola(e, a, o, dir)
		&"dos_bocas": _dos_bocas(e, a, o, dir, r)
		&"coz_y_rueda": _coz_y_rueda(e, a, o, dir, r)
		&"paraguazo": _paraguazo(e, a, o, dir, r)
		&"picoteo_contable": _picoteo_contable(e, a, o, dir, r)
		&"cuerpo_entero": _cuerpo_entero(e, a, o, at)
		&"paso_prohibido": _paso_prohibido(e, a, at, dir)
		&"cerradura_imaginaria": _cerradura_imaginaria(e, a, at, dir)
		&"reparto_justo": _reparto_justo(e, a, o, dir, r)
		&"medida_exacta": _medida_exacta(e, a, o, at)
		&"peso_justo": _peso_justo(e, a, at, dir)
		&"rueda_perdida": _rueda_perdida(e, a, o, at)
		&"desplome": _desplome(e, a, at, dir)
		&"puente_tendido": _puente_tendido(e, a, at, dir)
		&"lindero": _lindero(e, a, at, dir)
		&"encerrona": _encerrona(e, a, at, dir)
		&"cuatro_dobleces": _cuatro_dobleces(e, a, at, dir)
		&"siesta_de_dos": _siesta_de_dos(e, a, at, dir)
		&"arada_doble": _arada_doble(e, a, o, dir, r)
		&"hilera": _hilera(e, a, at, dir)
		&"dedos_entrelazados": _dedos_entrelazados(e, a, at, dir)
		&"tironeo": _tironeo(e, a, o, at)
		&"acarreo": _acarreo(e, a, at, dir)
		&"aguacero_partido": _aguacero_partido(e, a, at, dir)
		&"debe_y_haber": _debe_y_haber(e, a, o, dir)

## Aviso en el suelo mientras prepara: de cerca, por dónde pega; de lejos, tiza en el lugar donde va a pasar.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	match StringName(a.fx):
		&"estocada_manca", &"doblez", &"peldanos", &"puas_alambre", &"plegado", &"yugo", &"tablazos":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"plantado": return Telegraph.spawn(e, &"circle", o, dir, 1.9, 0.0, col, w)
		&"porcion": return Telegraph.spawn(e, &"cone", o, dir, reach, 60.0, col, w)
		&"arada_doble": return Telegraph.spawn(e, &"line", o, dir, reach, 8.4, TIZA, w)
		&"debe_y_haber": return Telegraph.spawn(e, &"line", o + dir, dir, 9.6, 5.2, TIZA, w)
		&"reparto_justo": return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, TIZA, w)
	if StringName(a.get("kind", "")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 100.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + V._flat(to)), dir, float(a.get("radius", 4.0)), 0.0, TIZA, w)


# --- La tiza y lo que junta ---

## Una marca de tiza que dura `t` segundos. No lastima.
static func _tiza(e: Enemy, at: Vector3, r: float, t: float) -> void:
	Telegraph.spawn(e, &"circle", R._piso(at), Vector3.FORWARD, r, 0.0, TIZA, t, true)

## Marca `p` y `q`, y a los `t` segundos lo que hay entre las dos se junta en la mitad. Las dos tiras comparten `ya`: pega una vez.
static func _une(e: Enemy, a: Dictionary, t: float, p: Vector3, q: Vector3, ancho: float, mult: float, ya := {}) -> void:
	var d := V._flat(q - p)
	if d.length() < 0.4:
		R._charco(e, a, t, JUNTA, p, ancho, mult, ya)
		return
	var dir := d.normalized()
	for s: float in [1.0, -1.0]:
		var punta := p if s > 0.0 else q
		_tiza(e, punta, ancho * 0.6, t)
		R._tira(e, a, t, JUNTA, punta, dir * s, d.length() * 0.5, ancho, mult, ya)


# --- De cerca ---

## Media armadura: estocada de este lado, y la mitad que le falta contesta con otra desde atrás del que la esquivó.
static func _estocada_manca(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, JUNTA, o, dir, r, 0.8, 0.9)
	_tiza(e, o + dir * (r + 1.2), 0.6, 0.5)
	R._tira(e, a, 0.5, JUNTA, o + dir * (r + 1.2), -dir, r, 1.3, 0.6)

## Puerta: la hoja barre desde la bisagra, y al volver roza menos lejos.
static func _portazo_solo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var bisagra := o - C._lado(dir) * 0.8
	var ya := {}
	for k in 3:
		R._gajo(e, a, 0.09 * k, JUNTA, bisagra, R._gira(dir, 46.0 - 46.0 * k), r, 46.0, 0.9, ya)
	R._gajo(e, a, 0.55, JUNTA, bisagra, R._gira(dir, -30.0), r * 0.65, 110.0, 0.5)

## Llave: el paletón y la cabeza pegan enfrentados, y va girando de a cuarto. Se la esquiva girando con ella.
static func _media_vuelta_llave(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 4:
		var ya := {}
		for s in 2:
			R._gajo(e, a, 0.3 * k, JUNTA, o, R._gira(dir, 45.0 * k + 180.0 * s), r, 42.0, 0.55, ya)

## Torta: muerde con la porción que no está. Exactamente sesenta grados: ni una miga al costado.
static func _porcion(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, JUNTA, o, dir, r, 60.0, 1.0)
	for s: float in [-1.0, 1.0]: # las migas
		R._charco(e, a, 0.35, JUNTA, o + R._gira(dir, 50.0 * s) * 1.7, 0.6, 0.4)

## Metro: tres tramos en zigzag, cada uno sale de donde terminó el otro.
static func _doblez(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	var p := o
	for k in 3:
		var d := R._gira(dir, [32.0, -42.0, 32.0][k])
		R._tira(e, a, 0.25 * k, JUNTA, p, d, r * 0.42, 0.75, 0.8, ya)
		p += d * r * 0.42

## Balanza: un platillo, el otro, y el fiel en el medio.
static func _platillazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	R._charco(e, a, 0.0, JUNTA, o + dir * r * 0.55 + l * 1.3, 1.15, 0.7)
	R._charco(e, a, 0.55, JUNTA, o + dir * r * 0.55 - l * 1.3, 1.15, 0.7)
	R._tira(e, a, 0.85, JUNTA, o, dir, r, 0.6, 0.5)

## Carreta: carga derecho y se le va para el lado de la pata de palo.
static func _atropello_cojo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var ya := {}
	var p := o
	for k in 5:
		var d := R._gira(dir, 17.0 * k)
		R._tira(e, a, 0.11 * k, JUNTA, p, d, 1.3, 1.6, 0.95, ya)
		p += d * 1.15

## Escalera: caen los peldaños pares y después los impares. Entre peldaño y peldaño hay lugar.
static func _peldanos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for paso in 2:
		var ya := {}
		for k in range(paso, 6, 2):
			R._tira(e, a, 0.5 * paso, JUNTA, o + dir * (0.6 + r * 0.16 * k) - l * 1.0, l, 2.0, 0.5, 0.75, ya)

## Ciempiés de tablones: cuatro tablas cruzadas que caen una adelante de la otra, a un paso de persona.
static func _tablazos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 4:
		var s := 1.0 if k % 2 == 0 else -1.0
		R._tira(e, a, 0.2 * k, JUNTA, o + dir * (0.7 + r * 0.26 * k) - l * s * 1.5, l * s, 3.0, 0.8, 0.5, {}, dir)

## Mojón: se planta, y la piedra gemela aparece tres metros adelante. Lo que quedó entre las dos es de ellas.
static func _plantado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, JUNTA, o, 1.9, 0.8)
	_une(e, a, 0.6, o + dir * 1.0, o + dir * (r + 1.2), 1.2, 0.8)

## Alambrado: tres hilos tirantes. Se pasa de costado, entre hilo e hilo.
static func _puas_alambre(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 3:
		R._tira(e, a, 0.14 * [1, 0, 2][k], JUNTA, o + l * (k - 1.0) * 1.35, dir, r, 0.4, 0.6)

## Grulla: baja en picada por el doblez largo y abre el ala por el doblez corto. Una cruz.
static func _plegado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, JUNTA, o, dir, r, 0.7, 0.85)
	var medio := o + dir * r * 0.6
	var l := C._lado(dir)
	_une(e, a, 0.4, medio - l * 2.2, medio + l * 2.2, 0.8, 0.55)

## Colchón: cae la mitad de adelante, cae la de atrás y se cierran sobre lo que haya en el doblez.
static func _doblado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	R._tira(e, a, 0.0, JUNTA, o + dir * r * 0.88 - l * 1.4, l, 2.8, 0.9, 0.5, {}, -dir)
	R._tira(e, a, 0.15, JUNTA, o + dir * 0.4 - l * 1.4, l, 2.8, 0.9, 0.5, {}, dir)
	R._tira(e, a, 0.55, JUNTA, o + dir * r * 0.55 - l * 1.4, l, 2.8, 1.3, 0.9)

## Buey: embiste con el lugar suyo y con el del hermano, y revolea el lado vacío.
static func _yugo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ya := {}
	R._tira(e, a, 0.0, JUNTA, o, dir, r, 1.0, 1.0, ya)
	R._tira(e, a, 0.0, JUNTA, o - l * 1.7, dir, r, 0.8, 0.7, ya)
	R._gajo(e, a, 0.5, JUNTA, o, -l, 3.0, 100.0, 0.7)

## Hormiga: apoya la silla de golpe. Dos patas adelante, dos patas atrás, y el asiento cae último.
static func _mudanza(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 4:
		var ya := {}
		R._charco(e, a, 0.12 * k, JUNTA, o + dir * (1.1 if k < 2 else 2.9) + l * (0.9 if k % 2 == 0 else -0.9), 0.45, 0.45, ya)
	R._charco(e, a, 0.75, JUNTA, o + dir * 2.0, 1.1, 0.8)

## Guante: aplaude con la mano que no tiene. Se cierra desde los dos costados y suena en el medio.
static func _palmada_sola(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var centro := o + dir * 2.0
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.0, JUNTA, centro + l * s * 2.4 - dir * 1.1, dir, 2.2, 0.8, 0.45, ya, -l * s)
	R._charco(e, a, 0.45, JUNTA, centro, 1.2, 0.95)

## Perro: muerde adelante y muerde atrás. A los costados no llega ninguno, hasta que se dan vuelta.
static func _dos_bocas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, JUNTA, o + dir * 0.4, dir, r, 64.0, 0.8)
	R._gajo(e, a, 0.35, JUNTA, o - dir * 0.4, -dir, r, 64.0, 0.8)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._gajo(e, a, 0.65, JUNTA, o, C._lado(dir) * s, r * 0.7, 80.0, 0.5, ya)

## Caballo carretilla: cascos adelante, rueda atrás, y otra vez cascos un paso más lejos.
static func _coz_y_rueda(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, JUNTA, o + dir * 1.4, 1.2, 0.8)
	R._tira(e, a, 0.4, JUNTA, o - dir * 0.5, -dir, r, 0.7, 0.8)
	R._charco(e, a, 0.7, JUNTA, o + dir * r * 0.85, 1.0, 0.6)

## Murciélago: clava la contera y recién ahí abre el paraguas.
static func _paraguazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, JUNTA, o, dir, r, 0.55, 0.8)
	R._aro(e, a, 0.4, JUNTA, o + dir * r * 0.8, 0.7, 2.1, 0.55, 1.0)

## Gallina: tres picotazos, izquierda, derecha y total.
static func _picoteo_contable(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		R._charco(e, a, 0.35 * k, JUNTA, o + R._gira(dir, [22.0, -22.0, 0.0][k]) * r * [0.6, 0.6, 0.75][k], [0.7, 0.7, 1.1][k], [0.45, 0.45, 0.8][k])


# --- Los grandes: dos mitades que se buscan ---

## Cuerpo entero: la mitad que falta aparece del otro lado del blanco. Se cargan una a la otra y se encuentran encima de él.
static func _cuerpo_entero(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	var otra := at + V._flat(at - o)
	_tiza(e, otra, 1.0, 0.8)
	_une(e, a, 0.8, o, otra, 1.8, 0.9)
	R._charco(e, a, 1.2, JUNTA, at, 2.8, 0.7)

## Paso prohibido: dos jambas a los costados del blanco y la hoja que se cierra tres veces, cada vez para otro lado.
static func _paso_prohibido(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 3:
		var corre: Vector3 = dir * [0.0, 1.7, -1.7][k]
		_une(e, a, 0.55 + 0.6 * k, at + corre - l * 3.6, at + corre + l * 3.6, 1.4, 0.65)

## Cerradura: pega todo menos el ojo, que tiene la forma de siempre: un redondel y una ranura. Y después pega el ojo.
static func _cerradura_imaginaria(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	_tiza(e, at, 1.5, 0.9)
	R._aro(e, a, 0.9, JUNTA, at, 1.7, 4.8, 0.9, 1.0)
	R._charco(e, a, 1.7, JUNTA, at, 1.7, 0.8)
	R._tira(e, a, 1.7, JUNTA, at, -dir, 4.8, 1.0, 0.8)

## Reparto justo: ocho porciones que caen de a dos, enfrentadas. Las dos últimas no caen nunca: esas eran las tuyas.
static func _reparto_justo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var orden := [0, 1, 2, 3]
	orden.shuffle()
	for k in 3:
		var ya := {}
		for s in 2:
			R._gajo(e, a, 0.55 + 0.6 * k, JUNTA, o, R._gira(dir, 45.0 * orden[k] + 180.0 * s), r, 44.0, 0.85, ya)

## Medida exacta: mide a cuánto estaba y marca esa distancia en redondo. Mide dos veces, corta una: la segunda es más finita y duele más.
static func _medida_exacta(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	var d := maxf(V._flat(at - o).length(), 2.2)
	R._aro(e, a, 0.6, JUNTA, o, d - 1.3, d + 1.3, 0.5, 1.0)
	R._aro(e, a, 1.5, JUNTA, o, d - 0.6, d + 0.6, 1.0, -1.0)
	_une(e, a, 1.5, o, at, 0.8, 0.6)

## Peso justo: un platillo grande y uno chico; se dan vuelta; y cuando empatan, baja el brazo de la balanza entre los dos.
static func _peso_justo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * 2.6
	for k in 2:
		var ya := {}
		R._charco(e, a, 0.5 + 0.9 * k, JUNTA, at + l, 2.5 if k == 0 else 1.1, 0.75, ya)
		R._charco(e, a, 0.5 + 0.9 * k, JUNTA, at - l, 1.1 if k == 0 else 2.5, 0.75, ya)
	_une(e, a, 2.2, at + l * 1.4, at - l * 1.4, 1.3, 0.8)

## Rueda perdida: la rueda que falta viene rodando desde atrás del blanco a encontrarse con la carreta.
static func _rueda_perdida(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	var dir := V._flat(at - o).normalized()
	if dir == Vector3.ZERO:
		dir = -e.global_basis.z
	var lejos := at + dir * 6.0
	var largo := V._flat(lejos - o).length()
	_tiza(e, lejos, 1.1, 0.5)
	var ya := {}
	for k in 6: # viene de a saltitos, no del todo derecho
		R._charco(e, a, 0.5 + 0.16 * k, JUNTA, lejos - dir * largo * 0.16 * k + C._lado(dir) * sin(k * 1.9) * 0.8, 1.0, 0.7, ya, -dir)
	R._tira(e, a, 1.7, JUNTA, o, dir, largo * 0.6, 1.9, 0.9)

## Desplome: las dos hojas caen cruzadas y en la bisagra pega dos veces.
static func _desplome(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 2:
		var d := R._gira(dir, 40.0 if k == 0 else -40.0)
		_une(e, a, 0.6 + 0.45 * k, at - d * 5.2, at + d * 5.2, 1.3, 0.7)
	R._charco(e, a, 1.6, JUNTA, at, 1.9, 0.7)

## Puente tendido: ponen un tablón de cada orilla, por turno, y el del medio es el que cierra.
static func _puente_tendido(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 6:
		var s := 1.0 if k % 2 == 0 else -1.0
		var lejos := 5.2 - 1.7 * floori(k / 2.0)
		R._tira(e, a, 0.45 + 0.2 * k, JUNTA, at + l * s * lejos - dir * 1.8, dir, 3.6, 1.4, 0.55, {}, -l * s)
	R._tira(e, a, 1.95, JUNTA, at - dir * 3.0, dir, 6.0, 2.0, 1.0)

## Lindero: cuatro mojones, cuatro lados que se marcan en orden, y al final el terreno se parte: una mitad es de ellos.
static func _lindero(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 4:
		var p := at + R._gira(dir, 45.0 + 90.0 * k) * 5.0
		var q := at + R._gira(dir, 135.0 + 90.0 * k) * 5.0
		_une(e, a, 0.45 + 0.22 * k, p, q, 0.8, 0.5)
	var lado := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	R._tira(e, a, 1.9, JUNTA, at + lado * 1.75 - dir * 3.5, dir, 7.0, 3.5, 1.0, {}, lado)

## Encerrona: seis postes y cinco hilos. El lado sin hilo es la tranquera; el que no salió por ahí se queda con el corral.
static func _encerrona(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var tranquera := randi() % 6
	var ya := {}
	for vuelta in 2:
		for k in 6:
			if k == tranquera:
				continue
			var r := 5.0 - 1.9 * vuelta
			_une(e, a, 0.5 + 0.7 * vuelta, at + R._gira(dir, 60.0 * k) * r, at + R._gira(dir, 60.0 * k + 60.0) * r, 0.6, 0.4, ya if vuelta == 0 else {})
	R._charco(e, a, 2.1, JUNTA, at, 3.0, 0.9)

## Cuatro dobleces: cada doblez une dos puntas opuestas del papel. El centro es siempre el peor lugar.
static func _cuatro_dobleces(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 4:
		var d := R._gira(dir, 45.0 * [0, 2, 1, 3][k]) * 5.0
		_une(e, a, 0.45 + 0.6 * k, at - d, at + d, 1.0, 0.6)

## Siesta de dos: salta de este lado y del otro, cada vez más juntos, hasta que se acuestan en el medio.
static func _siesta_de_dos(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 3:
		var l := R._gira(C._lado(dir), 60.0 * k)
		var ya := {}
		for s: float in [-1.0, 1.0]:
			R._charco(e, a, 0.35 + 0.7 * k, JUNTA, at + l * s * (4.2 - 1.4 * k), 1.7, 0.6, ya)
	C._area(e, a, R._piso(at), 2.3, 0.35, {"radius": 2.0, "linger": 1.6, "tick": 0.6, "knockback": 0.0})

## Arada doble: él abre los surcos pares de ida; los impares los abre el hermano, de vuelta. La tierra queda removida.
static func _arada_doble(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for paso in 2:
		var va := dir if paso == 0 else -dir
		var desde := o + dir * 0.8 if paso == 0 else o + dir * (r + 0.8)
		for k in range(paso, 6, 2):
			R._tira(e, a, 0.4 + 1.1 * paso + 0.12 * k, JUNTA, desde + l * (k - 2.5) * 1.45, va, r, 1.0, 0.75)
	for k in 3:
		C._area(e, a, R._piso(o + dir * r * (0.3 + 0.3 * k)), 2.3, 0.15, {"radius": 1.2, "linger": 1.8, "tick": 0.6, "knockback": 0.0})

## Hilera: dos filas de hormigas salen de las puntas, se cruzan en el blanco y siguen, cada una por la vereda de la otra.
static func _hilera(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for s: float in [-1.0, 1.0]:
		_tiza(e, at + l * s * 6.0, 0.9, 0.45)
		for k in 8:
			var x := 6.0 - 1.7 * k
			R._charco(e, a, 0.45 + 0.17 * k, JUNTA, at + l * s * x + dir * s * (0.0 if x > 0.5 else 1.6), 0.85, 0.45, {}, -l * s)

## Dedos entrelazados: cinco de acá, cuatro de allá, por los huecos de los primeros.
static func _dedos_entrelazados(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 5:
		R._tira(e, a, 0.5 + 0.06 * absi(k - 2), JUNTA, at - dir * 4.6 + l * (k - 2.0) * 1.9, dir, 7.4, 0.95, 0.7)
	for k in 4:
		_tiza(e, at + dir * 4.6 + l * (k - 1.5) * 1.9, 0.5, 1.4)
		R._tira(e, a, 1.4 + 0.06 * absi(k - 1), JUNTA, at + dir * 4.6 + l * (k - 1.5) * 1.9, -dir, 7.4, 0.95, 0.7)
	R._charco(e, a, 2.1, JUNTA, at, 1.6, 0.6)

## Tironeo: dos puntas de la soga, una de cada lado, y dos tirones. En el primero junta a todos; en el segundo ya están juntos.
static func _tironeo(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	var l := C._lado(V._flat(at - o).normalized()) * 5.0
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_tiza(e, at + l * s, 0.9, 0.7)
		R._tira(e, a, 0.7, R.IDA, at + l * s, -l.normalized() * s, 5.0, 3.0, R.MOJA, ya)
	_une(e, a, 1.7, at + l, at - l, 1.2, 0.7)
	R._charco(e, a, 1.7, JUNTA, at, 2.2, 0.7)

## Acarreo: da la vuelta por los dos costados al mismo tiempo y vuelca la carga del otro lado. Hay que salir para adelante.
static func _acarreo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for s: float in [-1.0, 1.0]:
		var ya := {}
		for k in 6:
			R._charco(e, a, 0.4 + 0.15 * k, JUNTA, at + R._gira(-dir, 36.0 * k * s) * 4.0, 1.2, 0.65, ya)
	R._gajo(e, a, 1.65, JUNTA, at + dir * 4.0, -dir, 5.6, 84.0, 0.95)

## Aguacero partido: llueve en medio mundo. El otro medio está seco porque ahí está el paraguas; después se lo lleva.
static func _aguacero_partido(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	for k in 2:
		R._gajo(e, a, 0.6 + 1.1 * k, JUNTA, at, l if k == 0 else -l, 5.2, 176.0, 0.85)
	for k in 5: # las goteras
		R._charco(e, a, 0.8 + 0.3 * k, JUNTA, at + R._gira(dir, 72.0 * k + randf() * 40.0) * 3.4, 0.7, 0.35)

## Debe y haber: dos columnas y cuatro renglones. Cada renglón se anota de un lado solo, y abajo el total los toma a los dos.
static func _debe_y_haber(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 4:
		var s := 1.0 if randf() < 0.5 else -1.0
		R._tira(e, a, 0.45 + 0.42 * k, JUNTA, o + dir * (2.0 + 2.2 * k) + l * s * 0.1, l * s, 2.6, 2.0, 0.65)
	_une(e, a, 2.6, o + dir * 0.8, o + dir * 10.0, 1.2, 0.95)

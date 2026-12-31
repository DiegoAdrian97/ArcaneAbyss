extends RefCounted
## Los cuarenta golpes de los bichos de Los Señuelos (Marjal de los Ecos): dos por especie, uno de cerca con el cuerpo y uno
## grande con engaño, ninguno repetido. En data: "shape": &"reclamo", "fx": cuál. En los grandes, lo que llama la atención es
## madera pintada: las marcas ocre son señuelos y no pegan nunca. Pega lo que hace ondas en el agua.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado y los charcos que quedan
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const LLAMADO := Color("ff9e33") ## el señuelo: grande, vistoso y de palo. Adentro no pasa nada
const ONDA := Color("58e0c8") ## lo que se mueve abajo del agua: pega

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"plomada_al_tobillo": _plomada_al_tobillo(e, a, o, dir)
		&"cuello_de_duelas": _cuello_de_duelas(e, a, o, dir, r)
		&"filo_de_tabla": _filo_de_tabla(e, a, o, dir, r)
		&"sacudir_la_presa": _sacudir_la_presa(e, a, o, dir, r)
		&"cano_y_culata": _cano_y_culata(e, a, o, dir, r)
		&"cuatro_remos": _cuatro_remos(e, a, o, dir, r)
		&"graznido_ronco": _graznido_ronco(e, a, o, dir, r)
		&"hoz_de_junco": _hoz_de_junco(e, a, o, dir, r)
		&"trompo_al_pie": _trompo_al_pie(e, a, o, dir)
		&"tres_anzuelos": _tres_anzuelos(e, a, o, dir, r)
		&"boca_de_mimbre": _boca_de_mimbre(e, a, o, dir, r)
		&"dos_formones": _dos_formones(e, a, o, dir)
		&"mecha_de_frente": _mecha_de_frente(e, a, o, dir, r)
		&"pincelada_cruzada": _pincelada_cruzada(e, a, o, dir, r)
		&"picada_a_plomo": _picada_a_plomo(e, a, o, dir, r)
		&"hachazo_prestado": _hachazo_prestado(e, a, o, dir, r)
		&"enrosque_corto": _enrosque_corto(e, a, o, dir)
		&"cornamenta_colgada": _cornamenta_colgada(e, a, o, dir, r)
		&"apretar_la_prensa": _apretar_la_prensa(e, a, o, dir, r)
		&"tablon_de_costado": _tablon_de_costado(e, a, o, dir, r)
		&"bandada_de_palo": _bandada_de_palo(e, a, at, dir)
		&"viento_que_no_hay": _viento_que_no_hay(e, a, o, dir, r)
		&"sombra_de_canto": _sombra_de_canto(e, a, at, dir)
		&"traer_la_presa": _traer_la_presa(e, a, o, dir, at)
		&"perdigonada": _perdigonada(e, a, o, dir, at)
		&"emboscada_de_juncos": _emboscada_de_juncos(e, a, o, dir, at)
		&"coro_desafinado": _coro_desafinado(e, a, o)
		&"huella_prestada": _huella_prestada(e, a, o, dir, r)
		&"trompo_de_charco": _trompo_de_charco(e, a, at, dir)
		&"brillo_y_anzuelo": _brillo_y_anzuelo(e, a, o, dir, at)
		&"embudo_sin_fondo": _embudo_sin_fondo(e, a, at, dir)
		&"ranura_y_lengueta": _ranura_y_lengueta(e, a, at, dir)
		&"zumbido_de_otro": _zumbido_de_otro(e, a, locked)
		&"trazo_sin_borrar": _trazo_sin_borrar(e, a, at, dir)
		&"la_vertical": _la_vertical(e, a, at, dir)
		&"raices_sin_arbol": _raices_sin_arbol(e, a, o, dir, r)
		&"rulo_largo": _rulo_largo(e, a, o, dir, r)
		&"pared_que_camina": _pared_que_camina(e, a, o, dir)
		&"tabla_cepillada": _tabla_cepillada(e, a, o, dir, r)
		&"siesta_en_el_medio": _siesta_en_el_medio(e, a, at, dir)

## Aviso mientras prepara: de cerca, por dónde pega; de lejos, el señuelo que se muestra primero. Las ondas salen después.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	var at := V._clamped(e, a, o + V._flat(to))
	match StringName(a.fx):
		&"cuello_de_duelas", &"filo_de_tabla", &"cano_y_culata", &"dos_formones", &"mecha_de_frente", &"hachazo_prestado", &"apretar_la_prensa":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.2)), col, w)
		&"cuatro_remos", &"enrosque_corto": return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, col, w)
		&"trompo_al_pie": return Telegraph.spawn(e, &"circle", o + dir * 0.6, dir, 1.4, 0.0, col, w)
		&"picada_a_plomo": return Telegraph.spawn(e, &"circle", o + dir * reach * 0.65, dir, 1.0, 0.0, col, w)
		&"viento_que_no_hay": return Telegraph.spawn(e, &"cone", o, dir, reach, 70.0, LLAMADO, w)
		&"huella_prestada", &"rulo_largo", &"tabla_cepillada": return Telegraph.spawn(e, &"line", o, dir, reach, 1.2, LLAMADO, w)
		&"raices_sin_arbol", &"pared_que_camina": return Telegraph.spawn(e, &"line", o, dir, reach, 2.2, LLAMADO, w)
		&"coro_desafinado": return Telegraph.spawn(e, &"circle", o, dir, 2.2, 0.0, LLAMADO, w)
	if StringName(a.get("kind", "")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 100.0)), col, w)
	return Telegraph.spawn(e, &"circle", at, dir, float(a.get("radius", 2.0)), 0.0, LLAMADO, w)


# --- El señuelo ---

## Un redondel ocre durante `t` segundos: madera pintada.
static func _pato(e: Enemy, at: Vector3, r: float, t: float) -> void:
	Telegraph.spawn(e, &"circle", R._piso(at), Vector3.FORWARD, r, 0.0, LLAMADO, t, true)

## Una tira ocre: por acá no pasa nadie.
static func _palo(e: Enemy, at: Vector3, dir: Vector3, largo: float, ancho: float, t: float) -> void:
	Telegraph.spawn(e, &"line", R._piso(at), dir, largo, ancho, LLAMADO, t, true)

static func _lado_al_azar() -> float:
	return 1.0 if randf() < 0.5 else -1.0


# --- De cerca ---

## Pato: revolea el plomo de la soga a ras del piso, de un lado al otro. Al volver ya soltó más soga.
static func _plomada_al_tobillo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for pasada in 2:
		var ya := {}
		var s := 1.0 if pasada == 0 else -1.0
		for k in 5:
			var d := R._gira(dir, (70.0 - 35.0 * k) * s)
			R._charco(e, a, 0.5 * pasada + 0.07 * k, ONDA, o + d * (1.5 + 1.3 * pasada), 0.7, 0.6, ya, R._gira(d, -90.0 * s))

## Ganso: el cuello son cuatro duelas que se destraban de a una. Al encogerse, la última trae de vuelta lo que tocó.
static func _cuello_de_duelas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 4:
		R._tira(e, a, 0.07 * k, ONDA, o + dir * r * 0.25 * k, dir, r * 0.25, 1.0 - 0.15 * k, 0.85, ya)
	R._tira(e, a, 0.62, ONDA, o + dir * r * 0.45, dir, r * 0.55, 0.7, 0.5, {}, -dir)

## Garza: entra de canto, finita como la tabla que es, y ahí adentro se da vuelta de plano.
static func _filo_de_tabla(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, ONDA, o, dir, r, 0.4, 0.9)
	var l := C._lado(dir) * _lado_al_azar()
	R._tira(e, a, 0.5, ONDA, o + dir * r * 0.55 - l * 1.9, l, 3.8, 1.9, 0.7, {}, l)

## Perro: agarra, sacude tres veces y suelta la presa adelante, como le enseñaron.
static func _sacudir_la_presa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		R._gajo(e, a, 0.18 * k, ONDA, o, R._gira(dir, 26.0 * (1.0 if k % 2 == 0 else -1.0)), r * 0.7, 56.0, 0.38)
	R._charco(e, a, 0.85, ONDA, o + dir * r * 0.85, 0.95, 0.65, {}, dir)

## Escopeta: deja caer el caño entero y, como no le quedan cartuchos, revolea la culata de atrás para adelante por los dos lados.
static func _cano_y_culata(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, ONDA, o + dir * 0.4, dir, r, 0.75, 1.0)
	var ya := {}
	for k in 3:
		for s: float in [-1.0, 1.0]:
			R._charco(e, a, 0.55 + 0.1 * k, ONDA, o + R._gira(dir, s * (150.0 - 42.0 * k)) * 1.9, 0.8, 0.6, ya)

## Bote: los cuatro remos, en el orden en que le salen: adelante, atrás, adelante, atrás. El primero va derecho y los otros cruzados.
static func _cuatro_remos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 4:
		var d := R._gira(dir, [8.0, -142.0, -38.0, 142.0][k])
		R._tira(e, a, 0.2 * k, ONDA, o + d * 0.7, d, r - 0.7, 1.1, 0.65)

## Reclamo: tres graznidos. El primero sale finito y llega lejos; el último es puro ruido y no llega a nada.
static func _graznido_ronco(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		R._gajo(e, a, 0.28 * k, ONDA, o, dir, r * (1.0 - 0.24 * k), 34.0 + 58.0 * k, 0.5)

## Juncal: la hoz trae para adentro y el haz de juncos se cierra encima.
static func _hoz_de_junco(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		R._gajo(e, a, 0.09 * k, ONDA, o, R._gira(dir, 48.0 - 48.0 * k), r, 50.0, 0.6, ya, -1.0)
	R._charco(e, a, 0.7, ONDA, o + dir * 0.6, 1.5, 0.75)

## Rana: baila sobre la púa y se va corriendo, un cuarto de vuelta por vez, alrededor de donde estaba el pie.
static func _trompo_al_pie(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var centro := o + dir * 1.7
	R._charco(e, a, 0.0, ONDA, o + dir * 0.6, 1.2, 0.6)
	for k in 4:
		R._charco(e, a, 0.3 + 0.17 * k, ONDA, centro + R._gira(-dir, 90.0 * (k + 1)) * 1.15, 0.75, 0.42)

## Carpa: la potera tiene tres puntas. Barre abierta, y en el rebote pasa por donde no había pasado.
static func _tres_anzuelos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		R._tira(e, a, 0.0, ONDA, o, R._gira(dir, 36.0 * (k - 1)), r, 0.45, 0.8, ya)
	var rebote := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.45, ONDA, o, R._gira(dir, 18.0 * s), r * 0.85, 0.45, 0.6, rebote, -dir)

## Nasa: aspira por el embudo y cierra las varas. De ahí para afuera es más fácil; para adentro, ya es tarde.
static func _boca_de_mimbre(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, ONDA, o, dir, r, 64.0, 0.35, {}, -1.0)
	R._charco(e, a, 0.42, ONDA, o + dir * 1.3, 1.05, 0.95)
	R._gajo(e, a, 0.8, ONDA, o + dir * 0.6, dir, r * 0.6, 64.0, 0.4, {}, 1.0)

## Coipo: trabaja con los dos formones a la vez y avanza: tac tac, tac tac, tac tac.
static func _dos_formones(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 3:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			R._tira(e, a, 0.24 * k + (0.08 if s > 0.0 else 0.0), ONDA, o + dir * (0.6 + 0.95 * k) + l * s * 0.42, dir, 1.05, 0.5, 0.55, ya)

## Mosquito: apoya la mecha y le da a la manivela. Cinco vueltas en el mismo agujero, cada una más hondo.
static func _mecha_de_frente(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 5:
		R._tira(e, a, 0.13 * k, ONDA, o, dir, r * (0.6 + 0.1 * k), 0.5, 0.26, {}, -dir if k < 4 else dir)

## Vecino: tacha con el pincel grande. Dos trazos en cruz, y una gota que cae tarde donde se cruzan.
static func _pincelada_cruzada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var medio := o + dir * r * 0.8
	for k in 2:
		var d := R._gira(dir, 52.0 * (1.0 if k == 0 else -1.0))
		R._tira(e, a, 0.26 * k, ONDA, medio - d * 1.8, d, 3.6, 0.8, 0.6)
	C._area(e, a, medio, 0.65, 0.35, {"radius": 1.1, "linger": 1.0, "tick": 0.5})

## Martín: baja a plomo. La punta pega chico y fuerte; el salpicón, grande y flojo.
static func _picada_a_plomo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var at := o + dir * r * 0.65
	R._charco(e, a, 0.0, ONDA, at, 0.75, 1.0)
	R._aro(e, a, 0.4, ONDA, at, 0.9, 1.9, 0.45, 1.0)

## Tortuga: corcovea y el hacha que tiene clavada baja sola. Después se acomoda y pisa.
static func _hachazo_prestado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, ONDA, o + dir * r * 0.35, dir, r * 0.65, 0.65, 1.1)
	R._charco(e, a, 0.6, ONDA, o, 1.7, 0.5)

## Anguila: se enrosca alrededor de sí misma y aprieta. El ojo de la viruta queda al lado de ella.
static func _enrosque_corto(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var s := _lado_al_azar()
	var ya := {}
	for k in 8:
		R._charco(e, a, 0.05 * k, ONDA, o + R._gira(dir, 45.0 * k * s) * 2.5, 0.85, 0.75, ya, R._gira(dir, (45.0 * k + 90.0) * s))
	R._charco(e, a, 0.72, ONDA, o, 1.5, 0.6)

## Trofeo: embiste con la cornamenta torcida. Cada asta se abre en dos: las puntas de adentro se cruzan adelante y las de afuera abren el paso.
static func _cornamenta_colgada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	var puntas := {}
	for s: float in [-1.0, 1.0]:
		var d := R._gira(dir, 14.0 * s)
		var horqueta := o + d * r * 0.6
		R._tira(e, a, 0.0, ONDA, o, d, r * 0.6, 0.65, 0.8, ya)
		for q: float in [-20.0, 52.0]:
			R._tira(e, a, 0.24, ONDA, horqueta, R._gira(dir, q * s), r * 0.5, 0.5, 0.6, puntas, dir)

## Cangrejo: las dos prensas arriman desde los costados, dan una vuelta de tornillo, y otra.
static func _apretar_la_prensa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 3:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			R._tira(e, a, 0.3 * k, ONDA, o + l * s * (1.9 - 0.72 * k), dir, r, 0.6, 0.55, ya, -l * s)

## Carpincho: empuja con el morro, educadamente, y se acuesta de costado sin mirar quién estaba.
static func _tablon_de_costado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, ONDA, o + dir * r * 0.65, 1.2, 0.6, {}, dir)
	var l := C._lado(dir) * _lado_al_azar()
	R._tira(e, a, 0.6, ONDA, o - dir * 1.5 + l * 1.2, dir, 3.4, 2.2, 0.95, {}, l)


# --- Con engaño ---

## Pato: posa cinco patos en V, vistosos. Entre pato y pato el agua se mueve, y ahí es donde hay algo.
static func _bandada_de_palo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var v: Array[Vector3] = [at + dir * 2.6]
	for k in 2:
		for s: float in [-1.0, 1.0]:
			v.append(at + dir * (0.4 - 2.4 * k) + C._lado(dir) * s * (1.6 + 1.6 * k))
	for p in v:
		_pato(e, p, 0.8, 1.9)
	for k in 4: # de la punta para atrás, un lado y el otro
		var hasta := v[k + 1]
		var desde := v[maxi(k - 1, 0)]
		R._tira(e, a, 0.55 + 0.32 * k, ONDA, desde.lerp(hasta, 0.3), V._flat(hasta - desde).normalized(), V._flat(hasta - desde).length() * 0.4, 1.7, 0.6)
	R._charco(e, a, 1.85, ONDA, at - dir * 0.9, 1.2, 0.6)

## Ganso: se infla de frente, como si fuera a soplar. El viento de verdad viene de atrás y trae para él.
static func _viento_que_no_hay(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	Telegraph.spawn(e, &"cone", R._piso(o), dir, 3.6, 70.0, LLAMADO, 1.7, true)
	var l := C._lado(dir)
	for k in 4:
		R._tira(e, a, 0.5 + 0.3 * k, ONDA, o + dir * (r + 1.0 - 2.0 * k) - l * 4.0, l, 8.0, 1.3, 0.55, {}, -dir)

## Garza: muestra la silueta entera, de costado. Ella está de canto: dos tajos finitos que la cruzan por las orillas.
static func _sombra_de_canto(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	_palo(e, at - l * 3.0, l, 6.0, 2.0, 1.75)
	for k in 4:
		var s := 1.0 if k % 2 == 0 else -1.0
		R._tira(e, a, 0.5 + 0.35 * k, ONDA, at + dir * s * (1.55 + 1.1 * (k / 2)) - l * 4.5 * s, l * s, 9.0, 0.75, 0.55)

## Perro: marca dónde cayó la presa y sale a buscarla dando toda la vuelta por afuera. La presa ni se toca.
static func _traer_la_presa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	_pato(e, at, 1.9, 1.95)
	var s := _lado_al_azar()
	var ya := {}
	for k in 9:
		if k == 5:
			ya = {}
		R._charco(e, a, 0.45 + 0.14 * k, ONDA, at + R._gira(-dir, 40.0 * k * s) * 3.1, 1.15, 0.6, ya, R._gira(-dir, (40.0 * k + 90.0) * s))
	R._tira(e, a, 1.95, ONDA, o + dir * 0.6, dir, maxf(V._flat(at - o).length() - 2.6, 0.3), 1.4, 0.45)

## Escopeta: el caño apunta y nadie se queda adelante. Los perdigones salen abiertos y caen todos alrededor de la línea.
static func _perdigonada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var largo := maxf(V._flat(at - o).length() + 2.0, 6.0)
	_palo(e, o + dir * 0.8, dir, largo, 1.3, 1.6)
	for k in 8:
		var s := 1.0 if k % 2 == 0 else -1.0
		R._charco(e, a, 0.5 + 0.13 * k, ONDA, o + dir * largo * (0.4 + 0.09 * k) + C._lado(dir) * s * (1.7 + 0.35 * (k % 3)), 0.95, 0.5)

## Bote: se abre la tapa y todos miran la tapa. Por abajo ya se cruzaron los remos, dos veces.
static func _emboscada_de_juncos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	_pato(e, o, 1.6, 1.7)
	at = o + dir * maxf(V._flat(at - o).length(), 6.0) # que los remos no lleguen a la tapa
	for vuelta in 2:
		var ya := {}
		for k in 4:
			var d := R._gira(dir, 45.0 + 90.0 * k + 45.0 * vuelta)
			R._tira(e, a, 0.55 + 0.75 * vuelta, ONDA, at + d * (0.9 - 0.9 * vuelta), d, 4.2, 1.0, 0.7, ya, -d if vuelta == 0 else d)

## Reclamo: llama en tres redondeles pintados. Lo que contesta, contesta en los huecos, y viene de afuera.
static func _coro_desafinado(e: Enemy, a: Dictionary, o: Vector3) -> void:
	for k in 3:
		_aro_de_palo(e, o, 2.0 + 2.6 * k, 1.9)
	for k in 3:
		R._aro(e, a, 0.55 + 0.45 * k, ONDA, o, 7.9 - 2.6 * k, 9.0 - 2.6 * k, 0.65, -1.0)

## Un aro ocre hecho de doce tablas.
static func _aro_de_palo(e: Enemy, o: Vector3, r: float, t: float) -> void:
	for k in 12:
		var d := R._gira(Vector3.FORWARD, 30.0 * k)
		var l := C._lado(d)
		var largo := 2.0 * r * tan(PI / 12.0)
		_palo(e, o + d * r - l * largo * 0.5, l, largo, 0.5, t)

## Juncal: deja pisadas pintadas que se van para un lado. Él empieza por el otro y cruza por donde uno se corrió.
static func _huella_prestada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := _lado_al_azar()
	for k in 5:
		var paso := 0.3 if k % 2 == 0 else -0.3
		var falsa := R._gira(dir, (24.0 + 11.0 * k) * s)
		V._later(e, 0.1 * k + 0.01, _pato.bind(e, o + falsa * (1.4 + r * 0.17 * k) + C._lado(falsa) * paso, 0.55, 1.6))
		var real := R._gira(dir, -(20.0 - 9.0 * k) * s)
		R._charco(e, a, 0.5 + 0.24 * k, ONDA, o + real * (2.8 + r * 0.17 * k) + C._lado(real) * paso, 1.15, 0.6, {}, dir)

## Rana: el trompo pintado se queda clavado en el medio, quietito. El charco es el que gira, y cada vuelta lo abre más.
static func _trompo_de_charco(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	_pato(e, at, 1.0, 2.0)
	var s := _lado_al_azar()
	for k in 12:
		R._charco(e, a, 0.45 + 0.13 * k, ONDA, at + R._gira(dir, 62.0 * k * s) * (1.9 + 0.22 * k), 0.85, 0.42, {}, R._gira(dir, 62.0 * k * s))

## Carpa: brilla adelante para que uno mire. El anzuelo pasa por atrás y vuelve hacia ella con lo que encuentre.
static func _brillo_y_anzuelo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	_pato(e, o + dir * 1.9, 1.4, 1.8)
	at = o + dir * maxf(V._flat(at - o).length(), 5.7) # el anzuelo no cruza el brillo
	var fondo := at + dir * 3.2
	R._tira(e, a, 0.5, ONDA, fondo - C._lado(dir) * 3.2, C._lado(dir), 6.4, 1.1, 0.6, {}, -dir)
	var ya := {}
	for k in 3:
		var d := R._gira(-dir, 22.0 * (k - 1))
		R._tira(e, a, 1.0 + 0.12 * absi(k - 1), ONDA, fondo, d, 5.4, 0.9, 0.75, ya, -dir)
	R._charco(e, a, 1.65, ONDA, at - dir * 0.4, 1.3, 0.5)

## Nasa: el tejido se cierra de afuera para adentro, vuelta por vuelta. La única salida es la que está pintada.
static func _embudo_sin_fondo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var puerta := R._gira(dir, 60.0 * float(randi() % 6))
	_palo(e, at + puerta * 1.0, puerta, 5.0, 1.7, 2.2)
	for k in 4:
		var r := 5.2 - k
		var ya := {}
		for j in range(1, 6):
			var d := R._gira(puerta, 60.0 * j)
			var l := C._lado(d)
			R._tira(e, a, 0.55 + 0.38 * k, ONDA, at + d * r - l * r * 0.56, l, r * 1.12, 1.0, 0.5, ya, -d)

## Coipo: machihembrado. Sale una tabla sí y una no, y después encajan las que faltaban. Siempre avisa cuál es de adorno.
static func _ranura_y_lengueta(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for vez in 2:
		V._later(e, 0.05 + 0.95 * vez, func() -> void:
			var ya := {}
			for k in 5:
				var desde := at + l * 1.5 * (k - 2) - dir * 4.0
				if k % 2 == vez:
					R._tira(e, a, 0.65, ONDA, desde, dir, 8.0, 1.4, 0.75, ya)
				else:
					_palo(e, desde, dir, 8.0, 1.1, 0.65))

## Mosquito: el zumbido fuerte da vueltas lejos. El que pica no hace ruido, y pica donde uno está parado ahora.
static func _zumbido_de_otro(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 5:
		V._later(e, 0.05 + 0.34 * k, func() -> void:
			var at := C._ahora(e, a, locked)
			_pato(e, at + R._gira(Vector3.FORWARD, 100.0 * k) * 3.8, 1.0, 0.6)
			R._charco(e, a, 0.6, ONDA, at, 0.95, 0.5))

## Vecino: se ven las líneas del lápiz, en cruz. Arriba de la línea no pinta nunca: pinta los cuatro huecos, de a dos.
static func _trazo_sin_borrar(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	_palo(e, at - dir * 4.4, dir, 8.8, 0.9, 1.95)
	_palo(e, at - l * 4.4, l, 8.8, 0.9, 1.95)
	for vez in 3:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			var d := R._gira(dir, 45.0 + 90.0 * (vez % 2)) * s
			R._charco(e, a, 0.55 + 0.6 * vez, ONDA, at + d * 2.75, 1.45, 0.65, ya, d)

## Martín: pinta un redondel donde va a caer y cae ahí mismo, derechito, sin tocar a nadie. Lo que lastima es lo que levanta.
static func _la_vertical(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	_pato(e, at, 1.4, 1.9)
	EnemyAttacks.beam_visual(e, at + Vector3.UP * 8.0, at + Vector3.UP * 0.2, &"hielo", 0.05)
	R._aro(e, a, 0.6, ONDA, at, 1.7, 2.9, 0.75, 1.0)
	for k in 4: # y lo que levantó, vuelve a caer
		R._charco(e, a, 1.15 + 0.12 * k, ONDA, at + R._gira(dir, 45.0 + 90.0 * k) * 4.0, 1.3, 0.5)

## Tortuga: el hacha marca una línea derecha, grandota. Las raíces van por los costados, quebradas, y nadie las mira.
static func _raices_sin_arbol(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_palo(e, o + dir * 1.2, dir, r - 1.2, 1.6, 2.0)
	for s: float in [-1.0, 1.0]:
		var p := o + dir * 1.0 + C._lado(dir) * s * 1.5
		var ya := {}
		for k in 5:
			var d := R._gira(dir, s * (-34.0 if k % 2 == 0 else 20.0))
			R._tira(e, a, 0.5 + 0.2 * k, ONDA, p, d, r * 0.24, 1.2, 0.8, ya)
			p += d * r * 0.24

## Anguila: la tabla va derecho; la viruta, en rulos: medio rulo de un lado, medio del otro, sin pisar nunca la línea.
static func _rulo_largo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	_palo(e, o + dir * 0.8, dir, r, 0.7, 2.1)
	var s := _lado_al_azar()
	for k in 4:
		var medio := o + dir * (1.8 + r * 0.25 * k)
		var ya := {}
		for j in 4: # medio rulo por vez
			var d := R._gira(-dir, -(45.0 + 30.0 * j) * s)
			R._charco(e, a, 0.45 + 0.28 * k + 0.05 * j, ONDA, medio + d * 1.75, 0.8, 0.55, ya, R._gira(d, 90.0 * s))
		s = -s

## Trofeo: trajo la pared. Avanza entera, con una puerta pintada, y la puerta es de verdad: es lo único que no pega.
static func _pared_que_camina(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var hueco := -1.6 + 1.6 * float(randi() % 3)
	_palo(e, o + dir * 1.4 + l * hueco, dir, 8.6, 1.5, 2.3)
	for k in 5:
		var ya := {}
		var at := o + dir * (2.2 + 1.8 * k) + l * hueco
		for s: float in [-1.0, 1.0]:
			var largo := 4.4 - hueco * s
			R._tira(e, a, 0.55 + 0.34 * k, ONDA, at + l * s * 1.0, l * s, largo - 1.0, 1.1, 0.7, ya, dir)

## Cangrejo: pasa el cepillo a contraveta. Cada pasada saca una tira más angosta y deja la raya del medio sin tocar.
static func _tabla_cepillada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	_palo(e, o + dir * 1.0, dir, r, 0.8, 2.2)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			var t := 0.5 + 0.55 * k + (0.24 if s > 0.0 else 0.0)
			var ancho := 1.9 - 0.4 * k
			R._tira(e, a, t, ONDA, o + dir * 1.0 + l * s * (0.75 + ancho * 0.5), dir, r, ancho, 0.5, {}, dir if s < 0.0 else -dir)

## Carpincho: se duerme una siesta en el medio de todo y no lo despierta nadie. El que se arrima, descansa; alrededor, se cae el corral.
static func _siesta_en_el_medio(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	_pato(e, at, 1.6, 2.1)
	for vez in 3:
		var ya := {}
		var r := 2.5 + 1.1 * vez
		for k in 4:
			var d := R._gira(dir, 90.0 * k + 45.0 * (vez % 2))
			var l := C._lado(d)
			R._tira(e, a, 0.55 + 0.5 * vez, ONDA, at + d * r - l * r, l, r * 2.0, 1.2, 0.6, ya, d)

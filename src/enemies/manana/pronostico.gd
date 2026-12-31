extends RefCounted
## Los cuarenta golpes de las criaturas de Mañana Mejora (Cumbres Eternas): dos por especie, uno de cerca con el cuerpo y uno
## grande, ninguno repetido. En data: "shape": &"pronostico", "fx": cuál. Los grandes siguen la regla de la Oficina del Tiempo: un
## frente cálido solo no hace nada, un frente frío solo tampoco. El temporal se arma donde se pisan los dos, y ahí el piso se
## llena de puntos violetas: hay que salir de lo violeta, no de lo pintado.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado y dónde está el blanco
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos y charcos que pegan
const Q := preload("res://src/enemies/fuego_viejo/quema.gd") ## las mismas formas escritas como listas

const CERCA := Color("e4f2ff") ## los golpes de cerca
const CALIDO := Color("ff9a3c")
const FRIO := Color("3c9cff")
const CHOQUE := Color("c04cff") ## donde se pisan los dos: acá pega
const AVISO := 1.0 ## segundos que se ven los frentes antes de caer

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"cucharazo_giratorio": _cucharazo_giratorio(e, a, o, dir, r)
		&"bocado_de_manga": _bocado_de_manga(e, a, o, dir, r)
		&"lengua_de_buen_tiempo": _lengua_de_buen_tiempo(e, a, o, dir, r)
		&"espolonazo": _espolonazo(e, a, o, dir, r)
		&"cuatro_varillas": _cuatro_varillas(e, a, o, dir, r)
		&"tope_cargado": _tope_cargado(e, a, o, dir, r)
		&"cierre_de_solapa": _cierre_de_solapa(e, a, o, dir, r)
		&"zarpa_y_barrilito": _zarpa_y_barrilito(e, a, o, dir, r)
		&"latigazo_a_tierra": _latigazo_a_tierra(e, a, o, dir, r)
		&"tarascon_de_lona": _tarascon_de_lona(e, a, o, dir, r)
		&"mordida_en_compas": _mordida_en_compas(e, a, o, dir, r)
		&"acople": _acople(e, a, o, dir, r)
		&"sello_postal": _sello_postal(e, a, o, dir, r)
		&"patada_de_fondo": _patada_de_fondo(e, a, o, dir, r)
		&"instrumentos_colgando": _instrumentos_colgando(e, a, o, dir, r)
		&"mecha_y_nieve": _mecha_y_nieve(e, a, o, dir, r)
		&"abrazo_de_hierro": _abrazo_de_hierro(e, a, o, dir, r)
		&"picotazo_de_fecha": _picotazo_de_fecha(e, a, o, dir, r)
		&"portazo_de_persiana": _portazo_de_persiana(e, a, o, dir, r)
		&"puno_de_granizo": _puno_de_granizo(e, a, o, dir, r)
		&"rafaga_medida": _rafaga_medida(e, a, o, dir, at)
		&"viento_cruzado": _viento_cruzado(e, a, o, dir, at)
		&"baja_la_escalera": _baja_la_escalera(e, a, dir, at)
		&"tantos_milimetros": _tantos_milimetros(e, a, dir, at)
		&"ocho_varillas_sueltas": _ocho_varillas_sueltas(e, a, o, dir)
		&"cuento_de_ovejas": _cuento_de_ovejas(e, a, dir, at)
		&"noche_a_la_intemperie": _noche_a_la_intemperie(e, a, dir, at)
		&"sigan_al_perro": _sigan_al_perro(e, a, o, dir)
		&"tres_varas": _tres_varas(e, a, dir, at)
		&"siesta_interrumpida": _siesta_interrumpida(e, a, o, dir)
		&"vals_estirado": _vals_estirado(e, a, o, dir)
		&"repito_el_parte": _repito_el_parte(e, a, o, at)
		&"todo_junto": _todo_junto(e, a, dir, at)
		&"huellas_en_equis": _huellas_en_equis(e, a, dir, at)
		&"medicion_en_altura": _medicion_en_altura(e, a, dir, at)
		&"camino_despejado": _camino_despejado(e, a, o, dir)
		&"tres_hornallas": _tres_hornallas(e, a, dir, at)
		&"un_dia_por_hoja": _un_dia_por_hoja(e, a, dir, at)
		&"maxima_y_minima": _maxima_y_minima(e, a, o, dir, at)
		&"manana_mejora": _manana_mejora(e, a, dir, at)

## Aviso mientras prepara. De cerca, por dónde pega; de lejos, de dónde van a salir los frentes.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	match StringName(a.fx):
		&"lengua_de_buen_tiempo", &"tope_cargado", &"latigazo_a_tierra", &"tarascon_de_lona", &"patada_de_fondo", &"mecha_y_nieve":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"mordida_en_compas", &"sello_postal", &"picotazo_de_fecha": return Telegraph.spawn(e, &"circle", o + dir * reach * 0.6, dir, 1.4, 0.0, col, w)
		&"zarpa_y_barrilito": return Telegraph.spawn(e, &"circle", o + dir * reach * 0.5, dir, reach * 0.5, 0.0, col, w)
		&"rafaga_medida", &"ocho_varillas_sueltas", &"maxima_y_minima": return Telegraph.spawn(e, &"circle", o, dir, 1.8, 0.0, CALIDO, w)
		&"viento_cruzado", &"sigan_al_perro", &"siesta_interrumpida", &"camino_despejado": return Telegraph.spawn(e, &"line", o, dir, reach, 0.5, CALIDO, w)
		&"vals_estirado", &"repito_el_parte": return Telegraph.spawn(e, &"cone", o, dir, 3.5, 90.0, CALIDO, w)
	if StringName(a.get("kind", "melee")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 90.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + V._flat(to)), dir, 1.4, 0.0, FRIO, w)


# --- El pronóstico ---

## Pinta los frentes `desde` segundos después y, cuando termina el aviso, pega en lo que esté pisado por un cálido y por un frío.
static func _choque(e: Enemy, a: Dictionary, desde: float, calidos: Array, frios: Array, medio: Vector3, mult: float) -> void:
	if desde > 0.0:
		V._later(e, desde, func() -> void: _choque(e, a, 0.0, calidos, frios, medio, mult))
		return
	for q: Array in calidos:
		_pinta(e, q, CALIDO)
	for q: Array in frios:
		_pinta(e, q, FRIO)
	_puntea(e, calidos, frios, medio)
	var o := V._flat(medio)
	R._moja(e, a, AVISO, CHOQUE, R._piso(medio), mult, {}, func(p: Vector3) -> bool: return _alguno(calidos, p) and _alguno(frios, p),
		func(p: Vector3) -> Vector3: return p - o)

static func _pinta(e: Enemy, q: Array, tinte: Color) -> void:
	var at: Vector3 = q[1]
	var m: float = q[3]
	var n: float = q[4]
	match q[0]:
		&"tira": Telegraph.spawn(e, &"line", R._piso(at), q[2], m, n, tinte, AVISO, true)
		&"gajo": Telegraph.spawn(e, &"cone", R._piso(at), q[2], m, n, tinte, AVISO, true)
		&"charco": Telegraph.spawn(e, &"circle", R._piso(at), Vector3.FORWARD, m, 0.0, tinte, AVISO, true)
		&"aro": Q._doce(e, q, tinte, AVISO)

## Los puntos violetas: recorre una cuadrícula alrededor de `medio` y marca lo que quedó bajo los dos frentes. Hasta 26, repartidos.
static func _puntea(e: Enemy, calidos: Array, frios: Array, medio: Vector3) -> void:
	var puntos: Array[Vector3] = []
	for i in range(-9, 10):
		for j in range(-9, 10):
			var p := medio + Vector3(i + (0.5 if j % 2 != 0 else 0.0), 0.0, j) * 1.25
			if _alguno(calidos, V._flat(p)) and _alguno(frios, V._flat(p)):
				puntos.append(p)
	var salto := maxi(1, ceili(puntos.size() / 26.0))
	for k in range(0, puntos.size(), salto):
		Telegraph.spawn(e, &"circle", R._piso(puntos[k]) + Vector3.UP * 0.04, Vector3.FORWARD, 0.36, 0.0, CHOQUE, AVISO, true)

static func _alguno(frentes: Array, p: Vector3) -> bool:
	for q: Array in frentes:
		if _pisa(q, p):
			return true
	return false

## ¿`p` está adentro de ese frente? Justo hasta donde llega la pintura, sin agregar nada.
static func _pisa(q: Array, p: Vector3) -> bool:
	var dir: Vector3 = q[2]
	var m: float = q[3]
	var n: float = q[4]
	var d := p - V._flat(q[1])
	match q[0]:
		&"tira": return d.dot(dir) >= 0.0 and d.dot(dir) <= m and absf(d.dot(C._lado(dir))) <= n * 0.5
		&"gajo": return d.length() <= m and (d.length() < 0.3 or rad_to_deg(dir.angle_to(d)) <= n * 0.5)
		&"aro": return d.length() >= m and d.length() <= n
	return d.length() <= m


# --- De cerca: cada uno con lo que tiene ---

## Anemómetro brincón: la hélice da una vuelta entera, de a tercios; pega el tercio que te encuentra.
static func _cucharazo_giratorio(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		R._gajo(e, a, 0.05 + 0.14 * k, CERCA, o, R._gira(dir, 120.0 * k), r, 122.0, 0.95, ya)

## Manga hambrienta: traga para adentro y después escupe para afuera.
static func _bocado_de_manga(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.05, CERCA, o, dir, r, 50.0, 0.5, {}, -1.0)
	R._tira(e, a, 0.45, CERCA, o, dir, r, 1.5, 0.6)

## Rana de frasco: la lengua va derecho a la cara, y el panzazo cae donde terminó.
static func _lengua_de_buen_tiempo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 0.7, 0.6)
	R._charco(e, a, 0.5, CERCA, o + dir * r * 0.55, 1.7, 0.55)

## Tero pluviómetro: un espolón por ala, en tijera, y sale caminando como si nada.
static func _espolonazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for s: float in [-1.0, 1.0]:
		var d := R._gira(dir, -24.0 * s)
		R._tira(e, a, 0.05 if s < 0.0 else 0.22, CERCA, o - C._lado(dir) * s * 0.9, d, r + 0.3, 1.3, 0.55)

## Paraguas dado vuelta: cuatro varillas clavadas en abanico, una atrás de la otra.
static func _cuatro_varillas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 4:
		R._tira(e, a, 0.05 + 0.1 * k, CERCA, o, R._gira(dir, 27.0 - 18.0 * k), r, 0.75, 0.5)

## Oveja cúmulo: el tope descarga en el que toca y la chispa salta a los costados.
static func _tope_cargado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 1.8, 0.8)
	var l := C._lado(dir)
	R._tira(e, a, 0.38, CERCA, o + dir * r * 0.7 - l * 3.0, l, 6.0, 0.9, 0.5)

## Carpa desarmada: las dos solapas se cierran desde afuera y se juntan en el medio.
static func _cierre_de_solapa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		for s: float in [-1.0, 1.0]:
			R._tira(e, a, 0.05 + 0.13 * k, CERCA, o, R._gira(dir, (34.0 - 16.0 * k) * s), r, 0.95, 0.95, ya)

## Barrilito fiel: apoya las dos patas y revolea el barrilito por delante.
static func _zarpa_y_barrilito(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.05, CERCA, o + dir * r * 0.5, r * 0.5, 0.7)
	R._gajo(e, a, 0.42, CERCA, o, dir, r + 0.5, 100.0, 0.45)

## Ciempiés pararrayos: muerde adelante y la descarga busca tierra por la cola.
static func _latigazo_a_tierra(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r, 1.3, 0.85)
	R._tira(e, a, 0.3, CERCA, o, -dir, r * 1.3, 1.3, 0.7)

## Reposera mordelona: se cierra de golpe, rebota y se vuelve a cerrar un paso más adelante.
static func _tarascon_de_lona(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.05, CERCA, o, dir, r * 0.85, 1.7, 0.65)
	R._tira(e, a, 0.46, CERCA, o + dir * 1.1, dir, r * 0.85, 1.7, 0.55)

## Cocodrilo acordeón: tres mordidas en tiempo de vals: una fuerte y dos cortitas, cada vez más lejos.
static func _mordida_en_compas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		R._charco(e, a, 0.05 + 0.24 * k, CERCA, o + dir * r * (0.55 + 0.25 * k), 1.55 - 0.2 * k, 0.65 if k == 0 else 0.35)

## Altavoz pregonero: el chillido sale angosto y se va abriendo.
static func _acople(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		R._gajo(e, a, 0.05 + 0.16 * k, CERCA, o, dir, r * (1.0 - 0.18 * k), 30.0 + 50.0 * k, 0.95 - 0.1 * k, ya)

## Buzón lleno: dos puños de cartas: uno franquea y el otro certifica.
static func _sello_postal(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	R._charco(e, a, 0.05, CERCA, o + dir * r * 0.62 + l * 0.45, 1.25, 0.6)
	R._charco(e, a, 0.36, CERCA, o + dir * r * 0.62 - l * 0.45, 1.25, 0.6)

## Saltamontes de esquí: las dos tablas juntas, y el golpe corre por la nieve como una huella.
static func _patada_de_fondo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.05, CERCA, o + l * s * 0.42, dir, r, 0.85, 0.9, ya)
		R._tira(e, a, 0.4, CERCA, o + l * s * 0.42 + dir * r, dir, r * 0.9, 0.5, 0.45)

## Globo sonda: las cuatro plomadas barren en péndulo, ida y vuelta.
static func _instrumentos_colgando(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.05, CERCA, o, R._gira(dir, 22.0), r, 74.0, 0.55)
	R._gajo(e, a, 0.42, CERCA, o, R._gira(dir, -22.0), r, 74.0, 0.55)

## Topo sinfín: la mecha entra derecha y la nieve sale por el costado que no mirabas.
static func _mecha_y_nieve(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := 1.0 if randf() < 0.5 else -1.0
	R._tira(e, a, 0.05, CERCA, o, dir, r, 1.4, 0.9)
	R._gajo(e, a, 0.35, CERCA, o, R._gira(dir, 78.0 * s), r * 1.2, 56.0, 0.5)

## Osa estufa: cierra los brazos, y adentro del abrazo está la puerta abierta.
static func _abrazo_de_hierro(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.05, CERCA, o, dir, r, 130.0, 0.7)
	R._charco(e, a, 0.5, CERCA, o + dir * 1.3, 1.6, 0.6)

## Pavo almanaque: pica cuatro veces el mismo día y no se da por enterado.
static func _picotazo_de_fecha(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 4:
		R._charco(e, a, 0.05 + 0.13 * k, CERCA, o + dir * r * 0.66 + C._lado(dir) * (0.35 if k % 2 == 0 else -0.35), 1.05, 0.35)

## Casilla de persianas: una hoja, la otra, y la patada de la escalerita.
static func _portazo_de_persiana(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for s: float in [-1.0, 1.0]:
		R._gajo(e, a, 0.05 if s < 0.0 else 0.25, CERCA, o, R._gira(dir, 36.0 * s), r * 0.95, 78.0, 0.45)
	R._tira(e, a, 0.55, CERCA, o, dir, r, 1.0, 0.45)

## Temporal clavado: un puño, el otro, y el granizo que se desprende alrededor.
static func _puno_de_granizo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	R._charco(e, a, 0.05, CERCA, o + dir * r * 0.55 + l * 0.8, r * 0.46, 0.6)
	R._charco(e, a, 0.4, CERCA, o + dir * r * 0.55 - l * 0.8, r * 0.46, 0.6)
	for k in 5:
		R._charco(e, a, 0.85, CERCA, o + R._gira(dir, 72.0 * k + 36.0) * r * 0.95, 1.1, 0.4)


# --- Grandes: un frente cálido, uno frío, y lo que pasa en el medio ---

## Anemómetro brincón: tres aspas tibias giran sobre un anillo frío; a la segunda vuelta el anillo cambia de medida.
static func _rafaga_medida(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var d := V._flat(at - o).length()
	for k in 2:
		var aspas := []
		for j in 3:
			aspas.append(Q._tira(o, R._gira(dir, 120.0 * j + 60.0 * k), 11.0, 3.2))
		_choque(e, a, 0.95 * k, aspas, [[&"aro", o, Vector3.ZERO, maxf(d - 2.0 - 1.4 * k, 0.6), d + 2.0]], o, 0.85)

## Manga hambrienta: una corriente sale de la boca y la otra la cruza justo donde estás; después cruza más cerca.
static func _viento_cruzado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	for k in 2:
		_choque(e, a, 0.9 * k, [Q._tira(o, dir, 12.0, 4.2)], [Q._tira(at - dir * 4.0 * k - l * 7.0, l, 14.0, 3.4)], at, 0.85)

## Rana de frasco: los escalones pares primero y los impares después: hay que pasarse al que ya cayó.
static func _baja_la_escalera(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	for k in 2:
		var pasos := []
		for j in 3:
			pasos.append(Q._tira(at + dir * (3.6 * j - 3.6 + 1.8 * k) - l * 2.6, l, 5.2, 1.7))
		_choque(e, a, 0.75 * k, [Q._tira(at - dir * 5.4, dir, 11.4, 5.2)], pasos, at, 0.85)

## Tero pluviómetro: una mancha tibia y tres chaparrones; el tercero ya sabe adónde te corriste.
static func _tantos_milimetros(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	for k in 3:
		V._later(e, 0.02 + 0.55 * k, func() -> void:
			var p := C._ahora(e, a, at)
			_choque(e, a, 0.0, [Q._charco(p + R._gira(dir, 120.0 * k) * 1.4, 3.2)], [Q._charco(p - R._gira(dir, 120.0 * k) * 0.9, 1.9)], p, 0.6))

## Paraguas dado vuelta: se abre: cuatro gajos sí y cuatro no, y enseguida al revés.
static func _ocho_varillas_sueltas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 2:
		var gajos := []
		for j in 4:
			gajos.append(Q._gajo(o, R._gira(dir, 90.0 * j + 45.0 * k), 9.5, 45.0))
		_choque(e, a, 0.85 * k, gajos, [Q._charco(o, 9.5)], o, 0.85)

## Oveja cúmulo: una cerca tibia de lado a lado, y las ovejas la saltan de a una.
static func _cuento_de_ovejas(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	var cerca := Q._tira(at - l * 6.0, l, 12.0, 3.4)
	for k in 3:
		_choque(e, a, 0.45 * k, [cerca], [Q._charco(at + l * (3.2 - 3.2 * k), 2.1)], at, 0.8)

## Carpa desarmada: dos paños se cruzan y dejan armada una carpa donde estabas; al segundo tirón se arma de costado.
static func _noche_a_la_intemperie(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	for k in 2:
		var d := R._gira(dir, 90.0 * k)
		_choque(e, a, 0.95 * k, [Q._gajo(at - d * 4.6, d, 8.0, 52.0)], [Q._gajo(at + d * 4.6, -d, 8.0, 52.0)], at, 0.85)

## Barrilito fiel: el camino está tibio y las huellas, heladas: van cayendo hasta alcanzarte y pasan de largo.
static func _sigan_al_perro(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 4:
		_choque(e, a, 0.3 * k, [Q._tira(o, dir, 13.0, 4.4)], [Q._charco(o + dir * (2.4 + 3.0 * k) + C._lado(dir) * (0.6 if k % 2 == 0 else -0.6), 2.2)], o + dir * 6.5, 0.8)

## Ciempiés pararrayos: el rayo prueba tres varas en ronda; el cable frío pasa por todas y por vos.
static func _tres_varas(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	for k in 3:
		var d := R._gira(dir, 120.0 * k)
		_choque(e, a, 0.6 * k, [Q._charco(at + d * 1.7, 2.4)], [Q._tira(at - d * 5.5, d, 11.0, 2.6)], at, 0.65)

## Reposera mordelona: la lona se pliega al medio y después caen los dos costados.
static func _siesta_interrumpida(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	_choque(e, a, 0.0, [Q._tira(o + l * 1.7, dir, 11.0, 6.0)], [Q._tira(o - l * 1.7, dir, 11.0, 6.0)], o + dir * 5.5, 0.85)
	_choque(e, a, 0.9, [Q._tira(o, dir, 11.0, 9.4)], [Q._tira(o + l * 3.2, dir, 11.0, 3.6), Q._tira(o - l * 3.2, dir, 11.0, 3.6)], o + dir * 5.5, 0.85)

## Cocodrilo acordeón: el fuelle se estira en tres tiempos: cerca, al medio y lejos.
static func _vals_estirado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 3:
		_choque(e, a, 0.6 * k, [Q._gajo(o, dir, 11.4, 104.0)], [[&"aro", o, Vector3.ZERO, maxf(3.8 * k, 0.3), 3.8 * k + 3.9]], o + dir * 5.0, 0.8)

## Altavoz pregonero: dos bocinas que se pisan en el medio; y lo repite, por si te moviste.
static func _repito_el_parte(e: Enemy, a: Dictionary, o: Vector3, at: Vector3) -> void:
	for k in 2:
		V._later(e, 0.02 + 0.9 * k, func() -> void:
			var p := C._ahora(e, a, at)
			var d := V._dir(e, p)
			_choque(e, a, 0.0, [Q._gajo(o, R._gira(d, 17.0), 11.0, 56.0)], [Q._gajo(o, R._gira(d, -17.0), 11.0, 56.0)], o + d * 5.5, 0.8))

## Buzón lleno: cinco cartas tibias en el piso y el matasellos que pasa dos veces.
static func _todo_junto(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var cartas := []
	for j in 5:
		var d := R._gira(dir, 72.0 * j + 20.0)
		cartas.append(Q._tira(at + d * 1.2 - C._lado(d) * 1.7, C._lado(d), 3.4, 2.6))
	cartas.append(Q._charco(at, 1.4))
	_choque(e, a, 0.0, cartas, [Q._charco(at, 2.3)], at, 0.85)
	_choque(e, a, 0.85, cartas, [[&"aro", at, Vector3.ZERO, 2.2, 5.0]], at, 0.85)

## Saltamontes de esquí: una tabla tibia y una helada se cruzan arriba tuyo; en la bajada van en paralelo.
static func _huellas_en_equis(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	var x := R._gira(dir, 28.0)
	var y := R._gira(dir, -28.0)
	_choque(e, a, 0.0, [Q._tira(at - x * 6.5, x, 13.0, 2.8)], [Q._tira(at - y * 6.5, y, 13.0, 2.8)], at, 0.85)
	_choque(e, a, 0.8, [Q._tira(at - dir * 6.0 - l * 2.4, dir, 12.0, 3.6)], [Q._tira(at - dir * 6.0 - l * 1.2, dir, 12.0, 3.6)], at, 0.85)

## Globo sonda: toma dos medidas: primero el borde y después el centro.
static func _medicion_en_altura(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	_choque(e, a, 0.0, [Q._charco(at, 6.4)], [[&"aro", at, Vector3.ZERO, 3.2, 6.4]], at, 0.85)
	_choque(e, a, 0.9, [Q._charco(at + C._lado(dir) * 1.2, 3.0)], [Q._charco(at - C._lado(dir) * 1.2, 3.0)], at, 0.9)

## Topo sinfín: despeja el camino en espiral y al final amontona la nieve en las dos orillas.
static func _camino_despejado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 3:
		_choque(e, a, 0.35 * k, [Q._tira(o, dir, 12.0, 4.6)], [Q._gajo(o + dir * 3.9 * k, R._gira(dir, 12.0 - 12.0 * k), 4.4, 120.0)], o + dir * 6.0, 0.8)
	_choque(e, a, 1.5, [Q._tira(o + l * 3.4, dir, 12.0, 2.6), Q._tira(o - l * 3.4, dir, 12.0, 2.6)], [Q._tira(o, dir, 12.0, 11.0)], o + dir * 6.0, 0.7)

## Osa estufa: prende tres hornallas alrededor de la pava y después la corre de lugar.
static func _tres_hornallas(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	for k in 2:
		var hornallas := []
		for j in 3:
			hornallas.append(Q._charco(at + R._gira(dir, 120.0 * j + 60.0 * k) * 2.3, 2.5))
		_choque(e, a, 0.95 * k, hornallas, [Q._charco(at, 3.0) if k == 0 else [&"aro", at, Vector3.ZERO, 2.4, 5.0]], at, 0.85)

## Pavo almanaque: tres columnas y tres renglones: caen los casilleros del cruce, y a la hoja siguiente se corren.
static func _un_dia_por_hoja(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	for k in 2:
		var columnas := []
		var renglones := []
		for j in 3:
			columnas.append(Q._tira(at + l * (3.8 * j - 3.8 + 1.9 * k) - dir * 5.2, dir, 10.4, 1.9))
			renglones.append(Q._tira(at + dir * (3.8 * j - 3.8) - l * 5.2, l, 10.4, 2.4))
		_choque(e, a, 0.8 * k, columnas, renglones, at, 0.85)

## Casilla de persianas: la máxima viene de lejos y la mínima de cerca; se encuentran a tu altura y después se cruzan.
static func _maxima_y_minima(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var d := V._flat(at - o).length()
	_choque(e, a, 0.0, [[&"aro", o, Vector3.ZERO, maxf(d - 1.5, 0.4), d + 4.0]], [Q._charco(o, d + 1.5)], o, 0.85)
	_choque(e, a, 0.95, [Q._gajo(o, dir, d + 4.5, 150.0)], [Q._charco(o, maxf(d - 1.5, 2.6)), [&"aro", o, Vector3.ZERO, d + 1.5, d + 4.5]], o, 0.85)

## Temporal clavado: el frente entra por la izquierda, después por la espalda, y al final los dos se cierran sobre donde estés.
static func _manana_mejora(e: Enemy, a: Dictionary, dir: Vector3, at: Vector3) -> void:
	var l := C._lado(dir)
	_choque(e, a, 0.0, [Q._tira(at - l * 9.0, l, 11.5, 13.0)], [Q._tira(at + l * 9.0, -l, 11.5, 13.0)], at, 0.8)
	_choque(e, a, 1.0, [Q._tira(at - dir * 9.0, dir, 8.4, 15.0)], [Q._tira(at + dir * 3.0, -dir, 10.0, 15.0)], at - dir * 3.0, 0.8)
	V._later(e, 2.0, func() -> void:
		var p := C._ahora(e, a, at)
		_choque(e, a, 0.0, [Q._charco(p + l * 2.0, 4.4)], [Q._charco(p - l * 2.0, 4.4)], p, 0.9))

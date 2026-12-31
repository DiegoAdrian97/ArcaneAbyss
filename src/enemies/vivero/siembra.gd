extends RefCounted
## Los cuarenta golpes de las criaturas de El Vivero de Huecos (Dimensión del Vacío): dos por especie, uno de cerca con el cuerpo y
## uno grande que se siembra, ninguno repetido. En data: "shape": &"siembra", "fx": cuál. Los grandes empiezan con semillas verdes y
## chicas, que no lastiman: si alguien las pisa a tiempo se apagan y de ahí no sale nada. Las que nadie pisa se abren en un hueco
## violeta y ésas sí. No alcanza con correr: hay que elegir cuál pisar.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado y dónde está el blanco
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const SEMILLA := Color("a8ff5c") ## recién sembrada: no lastima y se apaga con el pie
const BOCA := Color("9a4dff") ## se está abriendo: pega al llenarse
const PISA := 0.8 ## radio de una semilla

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"embestida_con_vuelto": _embestida_con_vuelto(e, a, o, dir, r)
		&"siete_notas": _siete_notas(e, a, o, dir)
		&"vuelta_de_rueda": _vuelta_de_rueda(e, a, o, dir)
		&"dos_tijeretazos": _dos_tijeretazos(e, a, o, dir, r)
		&"tres_sacabocados": _tres_sacabocados(e, a, o, dir)
		&"tragar_y_devolver": _tragar_y_devolver(e, a, o, dir, r)
		&"tres_unias_por_mano": _tres_unias_por_mano(e, a, o, dir, r)
		&"portazo_de_tapa": _portazo_de_tapa(e, a, o, dir, r)
		&"beso_de_ventosa": _beso_de_ventosa(e, a, o, dir)
		&"panza_de_aire": _panza_de_aire(e, a, o, dir, r)
		&"cajonazo_y_riego": _cajonazo_y_riego(e, a, o, dir, r)
		&"azadonazo_en_ele": _azadonazo_en_ele(e, a, o, dir, r)
		&"plantador_al_piso": _plantador_al_piso(e, a, o, dir)
		&"tapa_y_goteo": _tapa_y_goteo(e, a, o, dir)
		&"campanazo": _campanazo(e, a, o, dir)
		&"revoleo_de_canuto": _revoleo_de_canuto(e, a, o, dir, r)
		&"barrenar": _barrenar(e, a, o, dir, r)
		&"mordisco_de_familia": _mordisco_de_familia(e, a, o, dir, r)
		&"dos_agujeros": _dos_agujeros(e, a, o, dir)
		&"barrida_en_caracol": _barrida_en_caracol(e, a, o, dir, r)
		&"alcancia_rota": _alcancia_rota(e, a, at, dir)
		&"digitacion": _digitacion(e, a, o, dir, r)
		&"queso_de_feria": _queso_de_feria(e, a, at)
		&"poda_en_cruz": _poda_en_cruz(e, a, at, dir)
		&"confeti": _confeti(e, a, locked)
		&"pozo_que_calza": _pozo_que_calza(e, a, at, dir)
		&"cueva_de_dos_bocas": _cueva_de_dos_bocas(e, a, at, dir)
		&"puertitas_en_ronda": _puertitas_en_ronda(e, a, at, dir)
		&"ojal_que_corre": _ojal_que_corre(e, a, o, dir, at)
		&"esporas": _esporas(e, a, at, dir)
		&"tres_hileras": _tres_hileras(e, a, at, dir)
		&"surco_sembrado": _surco_sembrado(e, a, o, dir, at)
		&"cantero_mayor": _cantero_mayor(e, a, at, dir)
		&"trago_en_tres": _trago_en_tres(e, a, at)
		&"siesta_mentirosa": _siesta_mentirosa(e, a, at, dir)
		&"tres_canutos": _tres_canutos(e, a, o, dir, r)
		&"viruta_en_espiral": _viruta_en_espiral(e, a, at, dir)
		&"tunel_de_gusano": _tunel_de_gusano(e, a, at, dir)
		&"hoja_perforada": _hoja_perforada(e, a, at, dir)
		&"todo_al_medio": _todo_al_medio(e, a, at, dir)

## Aviso mientras prepara: de cerca, por dónde pega; de lejos, la mano que va a sembrar, todavía sin lastimar.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	match StringName(a.fx):
		&"embestida_con_vuelto", &"barrenar", &"azadonazo_en_ele", &"cajonazo_y_riego":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"vuelta_de_rueda", &"tragar_y_devolver", &"barrida_en_caracol": return Telegraph.spawn(e, &"circle", o, dir, 2.2, 0.0, col, w)
		&"panza_de_aire": return Telegraph.spawn(e, &"circle", o, dir, 1.6, 0.0, col, w)
		&"plantador_al_piso", &"beso_de_ventosa", &"tapa_y_goteo", &"tres_sacabocados":
			return Telegraph.spawn(e, &"circle", o + dir * 2.0, dir, 1.3, 0.0, col, w)
		&"dos_agujeros": return Telegraph.spawn(e, &"line", o + dir * 1.9 - C._lado(dir) * 1.75, C._lado(dir), 3.5, 1.5, col, w)
		&"digitacion": return Telegraph.spawn(e, &"line", o, dir, reach, 0.5, SEMILLA, w)
		&"tres_canutos": return Telegraph.spawn(e, &"line", o + dir * 1.8 - C._lado(dir) * 3.2, C._lado(dir), 6.4, 0.5, SEMILLA, w)
	if StringName(a.get("kind", "melee")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 90.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + V._flat(to)), dir, 1.4, 0.0, SEMILLA, w)


# --- Semillas ---

## Siembra en `at` a los `nace` segundos. Tarda `crece` en abrirse: si nadie la pisa, `abre` recibe el punto y hace el hueco.
static func _siembra(e: Enemy, nace: float, crece: float, at: Vector3, abre: Callable) -> void:
	V._later(e, nace, func() -> void: _planta(e, R._piso(at), crece, abre))

static func _planta(e: Enemy, p: Vector3, crece: float, abre: Callable) -> void:
	var marca := Telegraph.spawn(e, &"circle", p, Vector3.FORWARD, PISA, 0.0, SEMILLA, crece)
	var t := e.create_tween()
	for k in maxi(1, roundi(crece * 10.0)):
		t.tween_interval(0.1)
		t.tween_callback(func() -> void:
			if e.is_dead() or not _pisada(e, p):
				return
			t.kill()
			if is_instance_valid(marca):
				marca.queue_free()
			EnemyFx.burst(e, p + Vector3.UP * 0.3, SEMILLA, 14, 2.5))
	t.tween_callback(func() -> void:
		if not e.is_dead():
			abre.call(p))

static func _pisada(e: Enemy, p: Vector3) -> bool:
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var q := c.world_position()
		if absf(q.y - p.y) < 2.0 and V._flat(q - p).length() < PISA + 0.25:
			return true
	return false

## La semilla más común: se abre en un hueco redondo de radio `r`.
static func _hueco(e: Enemy, a: Dictionary, nace: float, crece: float, at: Vector3, r: float, mult: float, abre := 0.5, ya := {}) -> void:
	_siembra(e, nace, crece, at, func(p: Vector3) -> void: R._charco(e, a, abre, BOCA, p, r, mult, ya))

static func _mano() -> float:
	return 1.0 if randf() < 0.5 else -1.0


# --- De cerca ---

## Chancha: embiste derecho con el hocico y del sacudón se le caen cuatro monedas, una en cada esquina.
static func _embestida_con_vuelto(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, BOCA, o, dir, r, 1.3, 0.85, {}, dir)
	for k in 4:
		R._charco(e, a, 0.36 + 0.07 * k, BOCA, o + R._gira(dir, 45.0 + 90.0 * k) * 2.1, 0.75, 0.45)

## Quena: siete notas, una atrás de la otra, subiendo en ese. La última es la más grande y la que más se oye.
static func _siete_notas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	for k in 7:
		R._charco(e, a, 0.09 * k, BOCA, o + dir * (0.9 + 0.45 * k) + l * sin(k * 1.05) * 0.95, 0.4 + 0.09 * k, 0.32 + 0.05 * k)

## Horma: da una vuelta entera alrededor de sí misma, rodando por el borde. Pasa una sola vez por cada uno.
static func _vuelta_de_rueda(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var ya := {}
	var s := _mano()
	for k in 7:
		R._charco(e, a, 0.09 * k, BOCA, o + R._gira(dir, 51.4 * k * s) * 1.9, 0.95, 0.95, ya, R._gira(dir, (51.4 * k + 90.0) * s))

## Tucán: abre las dos hojas bien anchas y las cierra. En la punta, donde se juntan, es donde corta.
static func _dos_tijeretazos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 2:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			R._tira(e, a, 0.3 * k, BOCA, o, R._gira(dir, (38.0 - 24.0 * k) * s), r, 0.55, 0.45, ya, R._gira(dir, -90.0 * s))
	R._charco(e, a, 0.56, BOCA, o + dir * (r - 0.6), 0.8, 0.75)

## Picaflor: tres sacabocados en triángulo, y el pedazo del medio, que quedó sin agarrarse de nada, se cae.
static func _tres_sacabocados(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var medio := o + dir * 2.0
	for k in 3:
		R._charco(e, a, 0.12 * k, BOCA, medio + R._gira(dir, 120.0 * k + 60.0) * 1.15, 0.55, 0.45)
	R._charco(e, a, 0.62, BOCA, medio, 1.25, 0.8)

## Brocal: chupa desde la orilla hacia el pozo y devuelve de un solo golpe, por adelante, todo lo que se tragó.
static func _tragar_y_devolver(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._aro(e, a, 0.0, BOCA, o, 1.4, r, 0.4, -1.0)
	R._tira(e, a, 0.55, BOCA, o, dir, r + 0.6, 1.8, 0.95, {}, dir)

## Vizcacha: tres uñas de una mano y tres de la otra. Los rasguños quedan cruzados.
static func _tres_unias_por_mano(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 2:
		var va := R._gira(dir, 28.0 if k == 0 else -28.0)
		var ya := {}
		for j in 3:
			R._tira(e, a, 0.34 * k, BOCA, o + dir * 0.5 + C._lado(va) * (j - 1) * 0.72, va, r - 0.5, 0.32, 0.65, ya)

## Migala: la tapa se le abre para atrás y empuja al que estaba a espaldas; después se cierra de un portazo para adelante.
static func _portazo_de_tapa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, BOCA, o, -dir, r * 0.75, 180.0, 0.4)
	R._gajo(e, a, 0.42, BOCA, o, dir, r, 180.0, 0.9, {}, -1.0)

## Lamprea: se prende y chupa tres veces en el mismo lugar. Cada vez agarra menos lugar y duele más.
static func _beso_de_ventosa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 3:
		R._charco(e, a, 0.26 * k, BOCA, o + dir * 2.0, 1.45 - 0.4 * k, 0.35 + 0.15 * k, {}, -dir)

## Bejín: aplasta con la panza y el aire se le escapa por cuatro costuras, en cruz: una para adelante. Entre dos costuras no llega.
static func _panza_de_aire(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, BOCA, o, 1.6, 0.75)
	var ya := {}
	for k in 4:
		R._gajo(e, a, 0.44, BOCA, o, R._gira(dir, 90.0 * k), r, 44.0, 0.6, ya)

## Almaciguera: cae con todo el cajón y después riega la vereda de un costado, cuatro chorritos seguidos.
static func _cajonazo_y_riego(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._tira(e, a, 0.0, BOCA, o + dir * 0.5, dir, r - 1.2, 2.2, 0.85)
	var l := C._lado(dir) * _mano()
	for k in 4:
		R._charco(e, a, 0.3 + 0.1 * k, BOCA, o + l * 1.9 + dir * (-0.6 + 1.05 * k), 0.65, 0.35)

## Jardinero: baja el azadón derecho y lo arrastra para un lado. La otra mano pincha lo que quedó en el codo.
static func _azadonazo_en_ele(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir) * _mano()
	R._tira(e, a, 0.0, BOCA, o, dir, r, 0.8, 0.75)
	R._tira(e, a, 0.28, BOCA, o + dir * (r - 0.5), l, 2.8, 1.0, 0.6, {}, l)
	R._charco(e, a, 0.6, BOCA, o + dir * 1.5 + l * 1.4, 0.8, 0.5)

## Hortelana: clava el plantador y la tierra se aparta en dos anillos, como el agua cuando cae una piedra.
static func _plantador_al_piso(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var p := o + dir * 2.6
	R._charco(e, a, 0.0, BOCA, p, 1.1, 1.05)
	R._aro(e, a, 0.36, BOCA, p, 1.3, 2.5, 0.6, 1.0)
	R._aro(e, a, 0.72, BOCA, p, 2.8, 4.0, 0.45, 1.0)

## Nepente: muerde con la tapa y el jugo se le vuelca por los dos bordes, abriéndose en ve.
static func _tapa_y_goteo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	R._charco(e, a, 0.0, BOCA, o + dir * 1.7, 1.15, 0.8, {}, -dir)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			R._charco(e, a, 0.3 + 0.13 * k, BOCA, o + R._gira(dir, 32.0 * s) * (1.5 + 0.95 * k), 0.5 + 0.08 * k, 0.35)

## Floripondio: la campana se hamaca de un lado al otro, cada vez más pesada, y cierra en el medio.
static func _campanazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var s := _mano()
	for k in 3:
		R._charco(e, a, 0.3 * k, BOCA, o + R._gira(dir, [-58.0, 58.0, 0.0][k] * s) * 2.1, 0.95 + 0.3 * k, 0.45 + 0.15 * k)

## Bicho canuto: da media vuelta y revolea la casa entera de atrás para adelante. Pega una vez, donde te encuentre.
static func _revoleo_de_canuto(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	var s := _mano()
	for k in 5:
		R._tira(e, a, 0.09 * k, BOCA, o, R._gira(dir, (180.0 - 45.0 * k) * s), r, 0.95, 0.95, ya, R._gira(dir, (90.0 - 45.0 * k) * s))

## Carpintero: la mecha entra siempre por el mismo agujero y cada vez más hondo.
static func _barrenar(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 5:
		R._tira(e, a, 0.13 * k, BOCA, o, dir, r * (0.48 + 0.13 * k), 0.6, 0.26 + 0.04 * k, {}, dir)

## Manzana: del agujero de la izquierda muerde el tío, del de la derecha la sobrina, y del medio el que manda.
static func _mordisco_de_familia(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 3:
		var va := R._gira(dir, [-62.0, 50.0, 0.0][k])
		var largo: float = [r * 0.7, r * 0.6, r][k]
		R._tira(e, a, 0.22 * k, BOCA, o, va, largo - 0.5, 0.5, 0.3)
		R._charco(e, a, 0.22 * k + 0.12, BOCA, o + va * largo, 0.65, 0.5, {}, -va)

## Perforadora: dos agujeros a la vez, siempre a la misma distancia. Avanza un renglón, se le corre la
## hoja medio paso y perfora otra vez: el medio, que la primera vez no toca, lo muerde la segunda.
static func _dos_agujeros(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	for k in 2:
		for s: float in [-1.0, 1.0]:
			R._charco(e, a, 0.42 * k, BOCA, o + dir * (1.5 + 1.6 * k) + l * (s + k) * 1.15, 0.8, 0.75)

## Remolino: barre una vuelta completa y en cada octavo se abre un poco más, como un caracol. Cierra adelante, con todo el largo.
static func _barrida_en_caracol(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	var s := _mano()
	for k in 9:
		R._gajo(e, a, 0.08 * k, BOCA, o, R._gira(dir, 45.0 * k * s), lerpf(1.5, r, k / 8.0), 48.0, 0.85, ya)


# --- De lejos: se siembra ---

## Chancha: se rompe sola y ruedan cinco monedas. La grande, la del medio, tarda un poco más en caer.
static func _alcancia_rota(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 5:
		_hueco(e, a, 0.06 * k, 1.0, at + R._gira(dir, 72.0 * k) * 3.0, 1.45, 0.65)
	_hueco(e, a, 0.3, 1.2, at + dir * 0.6, 2.2, 0.95, 0.6)

## Quena: siete agujeros en fila desde la boca. Se destapan de a uno, y el que tapás con el pie no suena.
static func _digitacion(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 7:
		_hueco(e, a, 0.05 * k, 0.8 + 0.1 * k, o + dir * (1.8 + (r - 1.0) / 6.0 * k), 1.2, 0.7, 0.4)

## Horma: agujeros de cualquier tamaño en cualquier lado, como en el queso. Nunca dos encimados.
static func _queso_de_feria(e: Enemy, a: Dictionary, at: Vector3) -> void:
	var hechos: Array[Vector3] = []
	for k in 24:
		var d := randf_range(0.0, 5.2)
		var p := at + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * d
		if hechos.size() == 8:
			break
		if hechos.all(func(q: Vector3) -> bool: return q.distance_to(p) > 2.3):
			_hueco(e, a, 0.07 * hechos.size(), 0.95, p, [1.9, 0.9, 1.4, 1.1, 1.7][hechos.size() % 5], 0.75)
			hechos.append(p)

## Tucán: cuatro tajos que van de afuera al medio. Cada semilla que pisás es una hoja de la tijera que no se cierra.
static func _poda_en_cruz(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 4:
		var d := R._gira(dir, 45.0 + 90.0 * k)
		_siembra(e, 0.14 * k, 0.95, at + d * 4.2, func(p: Vector3) -> void: R._tira(e, a, 0.45, BOCA, p, -d, 5.2, 1.3, 0.75, {}, -d))

## Picaflor: seis papelitos, uno atrás del otro, siempre donde estás parado. Quedarse quieto es pisarlos todos; correr, ninguno.
static func _confeti(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	for k in 6:
		V._later(e, 0.24 * k, func() -> void:
			var p := V._clamped(e, a, C._ahora(e, a, locked)) + Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)) * 1.6
			_hueco(e, a, 0.0, 0.7, p, 1.15, 0.55, 0.35))

## Brocal: una sola semilla, del otro lado tuyo. Si la dejás, el pozo que se abre es el que él estaba buscando.
static func _pozo_que_calza(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	_siembra(e, 0.0, 1.35, at + R._gira(dir, randf_range(-50.0, 50.0)) * 3.2, func(p: Vector3) -> void:
		R._charco(e, a, 0.9, BOCA, p, 5.6, 1.15, {})
		R._aro(e, a, 1.35, BOCA, p, 5.8, 7.0, 0.5, -1.0))

## Vizcacha: dos bocas, una de cada lado. Si quedan las dos, además se hunde el túnel que las une, y vos estás en el medio.
static func _cueva_de_dos_bocas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := R._gira(dir, 90.0 + randf_range(-25.0, 25.0))
	var bocas: Array[Vector3] = []
	for s: float in [-1.0, 1.0]:
		_siembra(e, 0.0, 1.1, at + l * s * 3.6, func(p: Vector3) -> void:
			R._charco(e, a, 0.45, BOCA, p, 1.7, 0.7)
			bocas.append(p)
			if bocas.size() == 2:
				R._tira(e, a, 0.75, BOCA, bocas[0], (bocas[1] - bocas[0]).normalized(), 7.2, 2.4, 1.05))

## Migala: seis puertitas alrededor tuyo. Se abren en ronda y todas para adentro.
static func _puertitas_en_ronda(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	for k in 6:
		var d := R._gira(dir, 60.0 * k * s)
		_siembra(e, 0.0, 0.8 + 0.16 * k, at + d * 3.8, func(p: Vector3) -> void: R._gajo(e, a, 0.4, BOCA, p, -d, 3.6, 62.0, 0.7, {}, -1.0))

## Lamprea: el ojal corre hacia vos en cuatro puntadas. Pisalo en cualquiera y se corta el hilo entero.
static func _ojal_que_corre(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	_puntada(e, a, o + dir * 1.8, at, C._lado(dir) * _mano(), 0)

static func _puntada(e: Enemy, a: Dictionary, desde: Vector3, at: Vector3, l: Vector3, n: int) -> void:
	var corre: float = [0.0, 1.5, -1.5, 0.0][n]
	var p := desde.lerp(at, n / 3.0) + l * corre
	_planta(e, R._piso(p), 0.5 if n < 3 else 0.8, func(q: Vector3) -> void:
		R._charco(e, a, 0.45, BOCA, q, 1.1 if n < 3 else 2.7, 0.5 if n < 3 else 1.1)
		if n < 3:
			_puntada(e, a, desde, at, l, n + 1))

## Bejín: dos esporas grandes. Cada una que revienta suelta tres más chicas alrededor, y ésas ya no sueltan nada.
static func _esporas(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for s: float in [-1.0, 1.0]:
		_siembra(e, 0.0, 0.95, at + l * s * 2.2, func(p: Vector3) -> void:
			R._charco(e, a, 0.45, BOCA, p, 1.7, 0.7)
			for k in 3:
				_hueco(e, a, 0.45, 0.8, p + R._gira(l * s, -70.0 + 70.0 * k) * 3.0, 1.2, 0.5))

## Almaciguera: tres hileras de dos cajones, que se hunden de adelante para atrás. Son cuadrados: las esquinas también cuentan.
static func _tres_hileras(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for k in 6:
		var p0 := at + dir * (k / 2 - 1) * 2.7 + l * (k % 2 - 0.5) * 2.9
		_siembra(e, 0.0, 0.8 + 0.35 * (k / 2), p0, func(p: Vector3) -> void: R._tira(e, a, 0.45, BOCA, p - dir * 1.25, dir, 2.5, 2.7, 0.75))

## Jardinero: camina de costado y va dejando semillas en el arco. Lo que brota apunta para donde está él.
static func _surco_sembrado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var s := _mano()
	var lejos := maxf(V._flat(at - o).length(), 3.5) + 1.6
	for k in 5:
		var d := R._gira(dir, (-44.0 + 22.0 * k) * s)
		_siembra(e, 0.16 * k, 0.95, o + d * lejos, func(p: Vector3) -> void: R._gajo(e, a, 0.45, BOCA, p, -d, 5.0, 34.0, 0.7))

## Hortelana: seis huecos cuidan al del medio, que crece despacio. Cuando se abre no queda cantero: pisalo antes.
static func _cantero_mayor(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 6:
		_hueco(e, a, 0.1 * k, 0.75, at + R._gira(dir, 60.0 * k + 30.0) * 3.4, 1.3, 0.55)
	_siembra(e, 0.2, 2.3, at, func(p: Vector3) -> void: R._charco(e, a, 0.85, BOCA, p, 5.4, 1.2))

## Nepente: una semilla y tres tragos. El primero chupa el medio, el segundo la vuelta y el tercero lo que quedaba.
static func _trago_en_tres(e: Enemy, a: Dictionary, at: Vector3) -> void:
	_siembra(e, 0.0, 1.0, at + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 1.8, func(p: Vector3) -> void:
		R._charco(e, a, 0.5, BOCA, p, 1.6, 0.8)
		R._aro(e, a, 1.05, BOCA, p, 1.8, 3.2, 0.65, -1.0)
		R._aro(e, a, 1.6, BOCA, p, 3.4, 4.8, 0.5, -1.0))

## Floripondio: cinco semillas, pero tres son soñadas y se deshacen solas. Las dos de verdad laten dos veces.
static func _siesta_mentirosa(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var cuales := [0, 1, 2, 3, 4]
	cuales.shuffle()
	for k in 5:
		var p := at + R._gira(dir, 72.0 * k) * 2.8
		if cuales.find(k) < 2:
			_hueco(e, a, 0.0, 1.4, p, 3.0, 0.95, 0.55)
			V._later(e, 0.55, func() -> void: Telegraph.spawn(e, &"circle", R._piso(p), dir, PISA * 1.5, 0.0, BOCA, 0.5, true))
		else:
			_siembra(e, 0.0, 1.4, p, func(q: Vector3) -> void: EnemyFx.burst(e, q + Vector3.UP * 0.3, SEMILLA, 6, 1.0))

## Bicho canuto: apoya tres canutos al lado suyo. Para tapar alguno hay que ir hasta donde está él.
static func _tres_canutos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 3:
		_siembra(e, 0.18 * k, 1.05, o + dir * 1.8 + l * (k - 1) * 2.6, func(p: Vector3) -> void: R._tira(e, a, 0.5, BOCA, p, dir, r, 2.0, 0.9, {}, dir))

## Carpintero: entra por un solo punto y la viruta sale en espiral, cada vuelta más ancha.
static func _viruta_en_espiral(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := _mano()
	_siembra(e, 0.0, 1.0, at + dir * 1.4, func(p: Vector3) -> void:
		for k in 10:
			R._charco(e, a, 0.4 + 0.1 * k, BOCA, p + R._gira(dir, 58.0 * k * s) * (0.42 * k), 0.8 + 0.07 * k, 0.45))

## Manzana: el gusano entra por un lado y sale por otro, tres veces. Si le tapás una salida, ese tramo no se hunde.
static func _tunel_de_gusano(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir) * _mano()
	var paso: Array[Vector3] = [at - dir * 3.4 - l * 1.8, at - dir * 1.2 + l * 2.2, at + dir * 1.2 - l * 2.2, at + dir * 3.4 + l * 1.8]
	for k in range(1, 4):
		var de := paso[k - 1]
		_siembra(e, 0.32 * k - 0.32, 0.9, paso[k], func(p: Vector3) -> void:
			var ya := {}
			R._tira(e, a, 0.4, BOCA, de, V._flat(p - de).normalized(), V._flat(p - de).length(), 1.1, 0.7, ya)
			R._charco(e, a, 0.6, BOCA, p, 1.5, 0.8, ya))

## Perforadora: seis agujeros en dos columnas; gira la hoja y perfora otra vez. El margen y el renglón del medio quedan enteros.
static func _hoja_perforada(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for v in 2:
		var largo := R._gira(dir, 90.0 * v)
		var l := C._lado(largo)
		for k in 6:
			_hueco(e, a, 0.95 * v, 0.8, at + largo * (k / 2 - 1) * 2.8 + l * (k % 2 - 0.5) * 4.4, 1.25, 0.7, 0.4)

## Remolino: ocho recortes en ronda. Si quedan cinco o más sin pisar, se juntan todos en el medio.
static func _todo_al_medio(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var quedan: Array[Vector3] = []
	for k in 8:
		_siembra(e, 0.05 * k, 1.2, at + R._gira(dir, 45.0 * k) * 4.0, func(p: Vector3) -> void:
			R._charco(e, a, 0.45, BOCA, p, 1.2, 0.5, {}, V._flat(at - p))
			quedan.append(p)
			if quedan.size() == 5:
				R._charco(e, a, 1.0, BOCA, at, 3.1, 1.1))

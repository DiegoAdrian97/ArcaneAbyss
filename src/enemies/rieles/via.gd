extends RefCounted
## Los cuarenta golpes de los bichos de Punta de Rieles (Ciudad de las Agujas): dos por especie, uno de cerca con el cuerpo y uno
## grande con la vía, ninguno repetido. En data: "shape": &"via", "fx": cuál. Primero se tienden los rieles, que avisan y no
## lastiman; después corre un coche. Se cruza antes o después de que pase, y donde hay farol verde no pasa nadie.

const V := preload("res://src/enemies/vidriera_attacks.gd") ## apuntar y esperar
const C := preload("res://src/enemies/calcinada_attacks.gd") ## el costado y los charcos que quedan
const R := preload("res://src/enemies/ultima_pieza/resaca.gd") ## tiras, gajos, charcos y aros

const RIEL := Color("8fc4d6") ## los rieles tendidos: por acá va a pasar
const COCHE := Color("ff8b3a") ## lo que pasa: pega
const LIBRE := Color("58e58e") ## farol verde: por este ramal no viene nadie

static var _malla: BoxMesh ## el coche que se ve correr: uno para todos, estirado según el ancho

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var o := e.global_position
	var dir := V._dir(e, locked)
	var r := float(a.get("range", 3.0))
	var at := V._clamped(e, a, locked)
	match StringName(a.fx):
		&"manivelazo": _manivelazo(e, a, o, dir, r)
		&"cabezada": _cabezada(e, a, o, dir, r)
		&"lengua_de_agujas": _lengua_de_agujas(e, a, o, dir, r)
		&"dos_topes": _dos_topes(e, a, o, dir, r)
		&"chispa_de_vuelta": _chispa_de_vuelta(e, a, o, dir, r)
		&"rombo_articulado": _rombo_articulado(e, a, o, dir, r)
		&"cinco_agujeritos": _cinco_agujeritos(e, a, o, dir, r)
		&"farolazo": _farolazo(e, a, o, dir, r)
		&"brazo_caido": _brazo_caido(e, a, o, dir, r)
		&"cuna_quitapiedras": _cuna_quitapiedras(e, a, o, dir, r)
		&"salto_de_anden": _salto_de_anden(e, a, o, dir, r)
		&"rodada_corta": _rodada_corta(e, a, o, dir, r)
		&"din_don": _din_don(e, a, o)
		&"asiento_libre": _asiento_libre(e, a, o, dir, r)
		&"trompa_de_arena": _trompa_de_arena(e, a, o, dir, r)
		&"fleje": _fleje(e, a, o, dir, r)
		&"molinete": _molinete(e, a, o, dir)
		&"valijazo": _valijazo(e, a, o, dir, r)
		&"bajar_barrera": _bajar_barrera(e, a, o, dir, r)
		&"mordida_de_riel": _mordida_de_riel(e, a, o, dir, r)
		&"marcha_atras": _marcha_atras(e, a, at, dir)
		&"via_sonambula": _via_sonambula(e, a, at, dir)
		&"cambio_de_agujas": _cambio_de_agujas(e, a, o, dir, r)
		&"tope_contra_tope": _tope_contra_tope(e, a, at, dir)
		&"catenaria": _catenaria(e, a, o, dir, r)
		&"cruce_en_aspa": _cruce_en_aspa(e, a, at, dir)
		&"talonario": _talonario(e, a, o, dir, r)
		&"ultimo_coche": _ultimo_coche(e, a, at, dir)
		&"tres_vias": _tres_vias(e, a, o, dir, r)
		&"via_despejada": _via_despejada(e, a, o, dir)
		&"la_propia_cola": _la_propia_cola(e, a, at, dir)
		&"via_caracol": _via_caracol(e, a, at, dir)
		&"para_en_todas": _para_en_todas(e, a, o, dir, r)
		&"entre_andenes": _entre_andenes(e, a, at, dir)
		&"arena_en_la_via": _arena_en_la_via(e, a, at, dir)
		&"montana_rusa": _montana_rusa(e, a, o, dir, r)
		&"trasbordo": _trasbordo(e, a, at, dir)
		&"equipaje_perdido": _equipaje_perdido(e, a, at, dir)
		&"paso_a_nivel": _paso_a_nivel(e, a, at, dir)
		&"dos_curvas": _dos_curvas(e, a, o, dir, at)

## Aviso mientras prepara: de cerca, por dónde pega; de lejos, el color del riel en el lugar donde se va a tender la vía.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 3.0))
	var dir := V._dir(e, e.global_position + to)
	var o := e.global_position
	match StringName(a.fx):
		&"cabezada", &"dos_topes", &"chispa_de_vuelta", &"rombo_articulado", &"rodada_corta", &"trompa_de_arena", &"fleje", &"lengua_de_agujas":
			return Telegraph.spawn(e, &"line", o, dir, reach, float(a.get("ancho", 1.4)), col, w)
		&"din_don", &"molinete": return Telegraph.spawn(e, &"circle", o, dir, reach, 0.0, col, w)
		&"bajar_barrera":
			return Telegraph.spawn(e, &"line", o + dir * reach * 0.75 - C._lado(dir) * 2.7, C._lado(dir), 5.4, 2.2, col, w)
		&"asiento_libre":
			var l := C._lado(dir)
			return Telegraph.spawn(e, &"line", o + dir * reach * 0.62 - l * 2.7, l, 5.4, 1.5, col, w)
		&"brazo_caido":
			return Telegraph.spawn(e, &"line", o + dir * 1.1, C._lado(dir), reach, 1.2, col, w)
		&"cambio_de_agujas", &"catenaria", &"montana_rusa", &"para_en_todas", &"dos_curvas":
			return Telegraph.spawn(e, &"line", o, dir, reach, 2.0, RIEL, w)
		&"tres_vias", &"via_despejada": return Telegraph.spawn(e, &"line", o, dir, reach, 6.6, RIEL, w)
		&"talonario": return Telegraph.spawn(e, &"cone", o, dir, reach, 88.0, RIEL, w)
	if StringName(a.get("kind", "")) == &"melee":
		return Telegraph.spawn(e, &"cone", o, dir, reach, float(a.get("arc", 100.0)), col, w)
	return Telegraph.spawn(e, &"circle", V._clamped(e, a, o + V._flat(to)), dir, float(a.get("radius", 4.0)), 0.0, RIEL, w)


# --- La vía ---

static func _recta(p: Vector3, dir: Vector3, largo: float, tramos := 4) -> Array[Vector3]:
	var o: Array[Vector3] = []
	for i in tramos + 1:
		o.append(p + dir * largo * i / tramos)
	return o

## Un arco alrededor de `centro`, que arranca en `centro + desde * r0` y termina con radio `r1`.
static func _arco(centro: Vector3, desde: Vector3, r0: float, r1: float, grados: float, tramos: int) -> Array[Vector3]:
	var o: Array[Vector3] = []
	for i in tramos + 1:
		o.append(centro + R._gira(desde, grados * i / tramos) * lerpf(r0, r1, float(i) / tramos))
	return o

## Tiende los dos rieles de `via` durante `t` segundos. No lastiman.
static func _riel(e: Enemy, via: Array[Vector3], trocha: float, t: float, tinte := RIEL) -> void:
	for i in via.size() - 1:
		var d := V._flat(via[i + 1] - via[i])
		var l := C._lado(d.normalized())
		for s: float in [-0.5, 0.5]:
			Telegraph.spawn(e, &"line", R._piso(via[i] + l * trocha * s), d.normalized(), d.length(), 0.14, tinte, t, true)

## Un coche sale a los `t` segundos y recorre `via` a `vel` metros por segundo. Pega una sola vez en toda la pasada. Devuelve cuándo llega.
static func _coche(e: Enemy, a: Dictionary, t: float, via: Array[Vector3], trocha: float, vel: float, mult: float, ya := {}) -> float:
	var va := t
	var llega: Array[float] = [t]
	for i in via.size() - 1:
		var d := V._flat(via[i + 1] - via[i])
		R._tira(e, a, va, COCHE, via[i], d.normalized(), d.length(), trocha, mult, ya)
		va += d.length() / vel
		llega.append(va)
	_se_ve(e, via, llega, trocha)
	return va

## Rieles y coche juntos: la vía queda tendida hasta que el coche termina de pasar.
static func _pasa(e: Enemy, a: Dictionary, t: float, via: Array[Vector3], trocha: float, vel: float, mult: float, ya := {}) -> float:
	var fin := _coche(e, a, t, via, trocha, vel, mult, ya)
	_riel(e, via, trocha, fin)
	return fin

## Un farol en el suelo: naranja, viene; verde, no.
static func _farol(e: Enemy, at: Vector3, libre: bool, t: float) -> void:
	Telegraph.spawn(e, &"circle", R._piso(at), Vector3.FORWARD, 0.55, 0.0, LIBRE if libre else COCHE, t, true)

## El coche que se ve pasar (en el anfitrión; el invitado ve las marcas en el suelo).
static func _se_ve(e: Enemy, via: Array[Vector3], llega: Array[float], trocha: float) -> void:
	if not _malla:
		_malla = BoxMesh.new()
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("a8542c")
		m.emission_enabled = true
		m.emission = Color("ff9a3c")
		m.emission_energy_multiplier = 0.35
		MaterialLibrary.relieve(m, "hierro", true)
		_malla.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = _malla
	mi.visible = false
	EnemyFx.root_of(e).add_child(mi)
	mi.global_position = R._piso(via[0]) + Vector3.UP * 0.5
	mi.scale = Vector3(trocha * 0.8, 0.8, 1.5)
	var tw := mi.create_tween()
	tw.tween_interval(maxf(llega[0], 0.01))
	tw.tween_callback(mi.show)
	for i in via.size() - 1:
		var d := V._flat(via[i + 1] - via[i])
		tw.tween_callback(mi.set_rotation.bind(Vector3(0, atan2(-d.x, -d.z), 0)))
		tw.tween_property(mi, "global_position", R._piso(via[i + 1]) + Vector3.UP * 0.5, maxf(llega[i + 1] - llega[i], 0.02))
	tw.tween_callback(mi.queue_free)


# --- De cerca ---

## Zorra: la manivela sube de un lado y baja del otro. Adelante, atrás, y adelante más fuerte.
static func _manivelazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, COCHE, o, dir, r * 0.8, 70.0, 0.55)
	R._gajo(e, a, 0.35, COCHE, o, -dir, r * 0.8, 70.0, 0.55)
	R._gajo(e, a, 0.7, COCHE, o, dir, r, 90.0, 0.75)

## Durmiente: se cae de sueño, derecho como tabla, y ya en el piso se da vuelta para un costado.
static func _cabezada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir) * (1.0 if randf() < 0.5 else -1.0)
	R._tira(e, a, 0.0, COCHE, o, dir, r, 1.1, 1.0)
	var ya := {}
	for k in 2:
		R._tira(e, a, 0.6 + 0.2 * k, COCHE, o + l * 1.25 * (k + 1), dir, r, 1.1, 0.45, ya, l)

## Víbora: la lengua es una horqueta de agujas. Primero las dos puntas; después se cierra el cambio y pega al medio.
static func _lengua_de_agujas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.0, COCHE, o + dir * 0.6, R._gira(dir, 24.0 * s), r, 0.6, 0.6, ya)
	R._tira(e, a, 0.45, COCHE, o + dir * 0.6, dir, r, 0.8, 0.8)

## Carnero: dos topes redondos. En el medio, justo en el medio, no llega ninguno; hasta que da el segundo pasito.
static func _dos_topes(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.0, COCHE, o + C._lado(dir) * s * 1.05, dir, r, 0.9, 1.0, ya)
	R._charco(e, a, 0.65, COCHE, o + dir * (r * 0.6), 0.9, 0.6, {}, dir)

## Cigüeña: apoya el trole lejos, y la chispa vuelve hasta ella por donde estaba el cable.
static func _chispa_de_vuelta(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 5:
		R._charco(e, a, 0.13 * k, COCHE, o + dir * (r - r * 0.2 * k), 0.75, 0.9, ya, -dir)

## Mantis: el pantógrafo se estira en rombo. Pegan los cuatro lados; el centro del rombo, no.
static func _rombo_articulado(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	var largo := r * 0.5 / cos(deg_to_rad(38.0))
	for s: float in [-1.0, 1.0]:
		var codo := o + R._gira(dir, 38.0 * s) * largo
		R._tira(e, a, 0.0, COCHE, o, R._gira(dir, 38.0 * s), largo, 0.65, 0.8, ya)
		R._tira(e, a, 0.22, COCHE, codo, R._gira(dir, -38.0 * s), largo, 0.65, 0.8, ya)
	R._charco(e, a, 0.7, COCHE, o + dir * r, 0.9, 0.5)

## Pavo: pica el boleto cinco veces, de izquierda a derecha, con el pico.
static func _cinco_agujeritos(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	for k in 5:
		R._charco(e, a, 0.14 * k, COCHE, o + R._gira(dir, 56.0 - 28.0 * k) * r * 0.72, 0.62, 0.55)

## Inspector: revolea la linterna: izquierda cerca, derecha a media distancia, izquierda lejos.
static func _farolazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	for k in 3:
		var s := 1.0 if k % 2 == 0 else -1.0
		R._tira(e, a, 0.27 * k, COCHE, o + dir * (0.8 + r * 0.33 * k) - l * s * 0.4, l * s, 2.6, 0.9, 0.6)

## Semáforo: se le cae un brazo a la derecha y, cuando uno se corre, el otro a la izquierda.
static func _brazo_caido(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	R._tira(e, a, 0.0, COCHE, o + dir * 1.1 - l * 0.4, l, r, 1.1, 0.8, {}, dir)
	R._tira(e, a, 0.5, COCHE, o + dir * 1.1 + l * 0.4, -l, r, 1.1, 0.8, {}, dir)
	R._tira(e, a, 0.95, COCHE, o, dir, r * 0.8, 0.7, 0.5)

## Rinoceronte: el quitapiedras es una cuña. Al que agarra lo echa para el costado, nunca para adelante.
static func _cuna_quitapiedras(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		for s: float in [-1.0, 1.0]:
			R._tira(e, a, 0.13 * k, COCHE, o + dir * (1.4 + r * 0.3 * k), R._gira(-dir, 48.0 * s), 2.1, 0.7, 1.0, ya, C._lado(dir) * -s)

## Tranvía cachorro: salta encima, y de contento barre todo lo de atrás con la cola.
static func _salto_de_anden(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._charco(e, a, 0.0, COCHE, o + dir * r * 0.6, 1.25, 0.9)
	var ya := {}
	for k in 3:
		R._gajo(e, a, 0.5 + 0.1 * k, COCHE, o, R._gira(-dir, -50.0 + 50.0 * k), r * 0.75, 50.0, 0.45, ya)

## Bicho bolita: sale rodando por la mano derecha y vuelve por la izquierda, como corresponde.
static func _rodada_corta(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ida := {}
	var vuelta := {}
	for k in 3:
		R._tira(e, a, 0.09 * k, COCHE, o + l * 0.75 + dir * r * k / 3.0, dir, r / 3.0, 1.1, 0.8, ida)
		R._tira(e, a, 0.55 + 0.09 * k, COCHE, o - l * 0.75 + dir * r * (3 - k) / 3.0, -dir, r / 3.0, 1.1, 0.55, vuelta)

## Grillo: din pegado al cuerpo, don en un aro de afuera, din otra vez.
static func _din_don(e: Enemy, a: Dictionary, o: Vector3) -> void:
	R._charco(e, a, 0.0, COCHE, o, 1.9, 0.6)
	R._aro(e, a, 0.45, COCHE, o, 2.2, 3.5, 0.6, 1.0)
	R._charco(e, a, 0.95, COCHE, o, 1.9, 0.6)

## Banco: se corre para hacer lugar. De los tres asientos siempre queda uno libre, con la luz verde.
static func _asiento_libre(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var libre := randi() % 3
	var ya := {}
	for k in 3:
		var at := o + dir * r * 0.62 + l * 1.8 * (k - 1)
		if k == libre:
			_farol(e, at, true, 0.55)
			continue
		R._charco(e, a, 0.55, COCHE, at, 0.85, 1.0, ya, dir)

## Elefante: sopla arena para que no patinen las ruedas. Angosto en la trompa, ancho lejos.
static func _trompa_de_arena(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var ya := {}
	for k in 3:
		R._tira(e, a, 0.16 * k, COCHE, o + dir * r * k / 3.0, dir, r / 3.0, 0.9 + 1.1 * k, 0.95, ya)
	C._area(e, a, o + dir * r * 0.85, 0.5, 0.25, {"radius": 1.3, "linger": 1.4, "tick": 0.7})

## Riel: pega de punta y, sin levantarse, corre como la aguja de un reloj.
static func _fleje(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := 1.0 if randf() < 0.5 else -1.0
	var ya := {}
	R._tira(e, a, 0.0, COCHE, o, dir, r, 0.55, 0.8)
	for k in 4:
		R._tira(e, a, 0.4 + 0.12 * k, COCHE, o, R._gira(dir, s * 24.0 * (k + 1)), r, 0.55, 0.6, ya, R._gira(dir, s * 90.0))

## Mono: gira colgado de sí mismo con los dos puños abiertos, uno enfrente del otro.
static func _molinete(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	for k in 5:
		var ya := {}
		for s: float in [-1.0, 1.0]:
			R._charco(e, a, 0.17 * k, COCHE, o + R._gira(dir, 45.0 * k) * 2.2 * s, 0.95, 0.42, ya, R._gira(dir, 45.0 * k + 90.0) * s)

## Pelícano: cierra el pico de golpe, y del golpe se le vuelan tres valijas alrededor.
static func _valijazo(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var at := o + dir * r * 0.6
	R._charco(e, a, 0.0, COCHE, at, 1.1, 0.95)
	for k in 3:
		R._charco(e, a, 0.6 + 0.1 * k, COCHE, at + R._gira(dir, 60.0 + 120.0 * k) * 2.1, 0.8, 0.4)

## Jirafa: baja el cuello como una barrera. Primero toca cerca del poste, la punta llega última.
static func _bajar_barrera(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var l := C._lado(dir)
	var ya := {}
	for k in 3:
		R._tira(e, a, 0.13 * k, COCHE, o + dir * r * 0.75 + l * (1.8 * k - 2.7), l, 1.8, 2.2, 0.95, ya, -dir)

## Yacaré: muerde y gira sobre sí mismo, como con cualquier presa, aunque la presa sea un riel.
static func _mordida_de_riel(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	R._gajo(e, a, 0.0, COCHE, o, dir, r, 42.0, 0.85)
	var at := o + dir * r * 0.65
	for k in 3:
		var d := R._gira(dir, 45.0 + 60.0 * k)
		R._tira(e, a, 0.35 + 0.2 * k, COCHE, at - d * 1.7, d, 3.4, 0.6, 0.35)


# --- Con la vía ---

## Zorra: pasa de costa a costa y, cuando uno ya cruzó tranquilo, vuelve marcha atrás.
static func _marcha_atras(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var via := _recta(at - C._lado(dir) * 6.0, C._lado(dir), 12.0)
	var fin := _coche(e, a, 0.35, via, 1.8, 15.0, 0.85)
	var vuelta: Array[Vector3] = via.duplicate()
	vuelta.reverse()
	_riel(e, via, 1.8, _coche(e, a, fin + 0.45, vuelta, 1.8, 19.0, 0.7))

## Durmiente: la vía camina dormida. Pasa el coche, los rieles se corren dos metros y medio, y pasa otra vez.
static func _via_sonambula(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := 1.0 if randf() < 0.5 else -1.0
	for k in 3:
		_pasa(e, a, 0.35 + 0.65 * k, _recta(at - dir * 5.0 + C._lado(dir) * s * 2.5 * (k - 1), dir, 10.0, 3), 1.7, 18.0, 0.65)

## Víbora: un tronco y dos ramales. El farol verde está en el que queda libre; después cambia la aguja y cambian los faroles.
static func _cambio_de_agujas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var s := 1.0 if randf() < 0.5 else -1.0
	var cruce := o + dir * r * 0.4
	for k in 2:
		var va := s if k == 0 else -s
		var t := 0.5 + 1.0 * k
		V._later(e, t - 0.45, func() -> void:
			for q: float in [-1.0, 1.0]:
				var ramal: Array[Vector3] = [cruce, cruce + R._gira(dir, 30.0 * q) * r * 0.3, cruce + R._gira(dir, 30.0 * q) * r * 0.62]
				_farol(e, ramal[1] + C._lado(dir) * -q * 1.5, q != va, 0.8)
				if q != va:
					_riel(e, ramal, 1.7, 0.8, LIBRE)
					continue
				var via: Array[Vector3] = [o + dir * 0.8]
				via.append_array(ramal)
				_pasa(e, a, 0.45, via, 1.7, 17.0, 0.8))

## Carnero: dos coches por la misma vía, uno de cada punta. Donde se encuentran, mejor no estar.
static func _tope_contra_tope(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var ya := {}
	var fin := 0.0
	for s: float in [-1.0, 1.0]:
		var via := _recta(at + dir * s * 6.5, dir * -s, 5.6, 3)
		fin = _pasa(e, a, 0.4, via, 1.7, 13.0, 0.6, ya)
	R._charco(e, a, fin + 0.12, COCHE, at, 2.7, 0.9)

## Cigüeña: el cable va en zigzag de poste a poste. Los postes se encienden de a uno y la chispa pasa toda junta.
static func _catenaria(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var via: Array[Vector3] = [o + dir * 1.2]
	for k in 5:
		via.append(o + dir * (1.2 + (r - 1.2) * (k + 1) / 5.0) + C._lado(dir) * (2.2 if k % 2 == 0 else -2.2))
	for k in via.size():
		V._later(e, 0.12 * k, _farol.bind(e, via[k], false, 0.95 - 0.12 * k))
	_pasa(e, a, 0.95, via, 0.9, 42.0, 0.95)

## Mantis: dos vías cruzadas. Un coche por cada una, y no llegan juntos al cruce: hay que mirar para los dos lados.
static func _cruce_en_aspa(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := 1.0 if randf() < 0.5 else -1.0
	for k in 2:
		var d := R._gira(dir, 45.0 * s * (1.0 if k == 0 else -1.0))
		_pasa(e, a, 0.4 + 0.6 * k, _recta(at - d * 6.0, d, 12.0), 1.7, 15.0, 0.75)

## Pavo: abre el talonario en abanico. Va por un boleto, vuelve por el de al lado, y así hasta el quinto.
static func _talonario(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var t := 0.3
	for k in 5:
		var d := R._gira(dir, 40.0 - 20.0 * k)
		var via := _recta(o + d * 1.6, d, r - 1.6, 2)
		if k % 2 == 1:
			via.reverse()
		t = _pasa(e, a, t, via, 1.2, 26.0, 0.5) + 0.04

## Inspector: pasan dos coches seguidos y parece que ya está. Falta el último.
static func _ultimo_coche(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var d := R._gira(C._lado(dir), 20.0)
	var via := _recta(at - d * 6.0, d, 12.0, 3)
	for t: float in [0.35, 0.75, 1.75]:
		_coche(e, a, t, via, 2.0, 20.0, 0.6)
	_riel(e, via, 2.0, 2.35)

## Semáforo: tres vías juntas y un solo farol verde. Después cambian las luces y el verde es de otra.
static func _tres_vias(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var libre := randi() % 3
	for vez in 2:
		var verde := libre if vez == 0 else (libre + 1 + randi() % 2) % 3
		V._later(e, 1.15 * vez, func() -> void:
			var ya := {}
			for k in 3:
				var via := _recta(o + dir * 1.0 + C._lado(dir) * 2.2 * (k - 1), dir, r, 3)
				_farol(e, via[0], k == verde, 0.6)
				_farol(e, via[2], k == verde, 0.6)
				if k == verde:
					_riel(e, via, 1.7, 0.6, LIBRE)
				else:
					_pasa(e, a, 0.6, via, 1.7, 22.0, 0.75, ya))

## Rinoceronte: despeja la vía a cuña limpia: cuatro cuñas que avanzan y barren para los costados. Al que está muy al costado no lo toca.
static func _via_despejada(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3) -> void:
	_riel(e, _recta(o + dir, dir, 9.6, 2), 1.7, 1.7)
	var ya := {}
	for k in 4:
		for s: float in [-1.0, 1.0]:
			R._tira(e, a, 0.4 + 0.3 * k, COCHE, o + dir * (3.4 + 2.3 * k), R._gira(-dir, 55.0 * s), 3.4, 1.0, 0.95, ya, C._lado(dir) * -s)

## Tranvía cachorro: una vía redonda y dos vueltas atrás de su propia cola. Adentro del círculo no pasa.
static func _la_propia_cola(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var via := _arco(at, -dir, 3.4, 3.4, 360.0, 8)
	var t := 0.4
	for k in 2:
		t = _coche(e, a, t, via, 1.5, 19.0 + 5.0 * k, 0.65)
	_riel(e, via, 1.5, t)

## Bicho bolita: la vía es un caracol. Entra dando vueltas hasta el centro y ahí se abre.
static func _via_caracol(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var s := 1.0 if randf() < 0.5 else -1.0
	var fin := _pasa(e, a, 0.4, _arco(at, -dir, 5.4, 0.9, 600.0 * s, 14), 1.2, 24.0, 0.8)
	R._charco(e, a, fin + 0.25, COCHE, at, 1.6, 0.6)

## Grillo: el que para en todas. Avanza, frena, toca timbre en un redondel, y arranca para la siguiente.
static func _para_en_todas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var t := 0.35
	for k in 3:
		var via := _recta(o + dir * (0.8 + r * 0.3 * k), dir, r * 0.3, 2)
		t = _pasa(e, a, t, via, 1.5, 13.0, 0.5)
		R._charco(e, a, t + 0.18, COCHE, via[2], 2.1, 0.55)
		t += 0.4

## Banco: pasa un tren de cada lado y el andén del medio es seguro. Hasta que se levanta el banco.
static func _entre_andenes(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var ya := {}
	for s: float in [-1.0, 1.0]:
		_pasa(e, a, 0.45, _recta(at + l * 2.5 * s - dir * 5.0 * s, dir * s, 10.0, 3), 2.1, 15.0, 0.75, ya)
	R._tira(e, a, 1.75, COCHE, at - dir * 5.0, dir, 10.0, 2.4, 0.75, {}, l * (1.0 if randf() < 0.5 else -1.0))

## Elefante: arena la vía y pasa pisando. El coche es ancho y lento, y la arena queda un rato raspando.
static func _arena_en_la_via(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var via := _recta(at - C._lado(dir) * 5.5, C._lado(dir), 11.0, 4)
	_pasa(e, a, 0.5, via, 2.8, 9.0, 0.95)
	for k in 4:
		C._area(e, a, via[k].lerp(via[k + 1], 0.5), 0.6 + 0.3 * k, 0.25, {"radius": 1.5, "linger": 1.6 - 0.2 * k, "tick": 0.8})

## Riel: la vía sube y baja. El primer coche toca en los bajos; el segundo, donde el primero pasó por el aire.
static func _montana_rusa(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, r: float) -> void:
	var via := _recta(o + dir * 0.8, dir, r, 6)
	for i in via.size():
		via[i] += C._lado(dir) * 0.7 * sin(i * PI * 0.5)
	_riel(e, via, 2.0, 1.95)
	for coche in 2:
		var ya := {}
		var t := 0.45 + 0.75 * coche
		for i in range(coche, 6, 2):
			var d := V._flat(via[i + 1] - via[i])
			R._tira(e, a, t + 0.11 * i, COCHE, via[i], d.normalized(), d.length(), 2.0, 0.75, ya)

## Mono: tres ramales sueltos en triángulo, y salta de uno al otro. El triángulo del medio se salva si uno no se mueve.
static func _trasbordo(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	for k in 3:
		var d := R._gira(dir, 120.0 * k)
		_pasa(e, a, 0.4 + 0.5 * k, _recta(at + C._lado(d) * 2.4 - d * 4.6, d, 9.2, 3), 1.5, 22.0, 0.65)

## Pelícano: el coche pasa derecho, pero va perdiendo valijas para los dos lados, y las valijas se abren tarde.
static func _equipaje_perdido(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	var via := _recta(at - l * 6.0, l, 12.0)
	_pasa(e, a, 0.35, via, 1.6, 17.0, 0.7)
	for k in 5:
		V._later(e, 0.45 + 0.13 * k, func() -> void:
			R._charco(e, a, 0.75, COCHE, via[0] + l * 2.4 * (k + 0.5) + dir * (2.3 if k % 2 == 0 else -2.3), 1.35, 0.5))

## Jirafa: bajan dos barreras, una de cada lado, y entre las dos pasa el coche. Las barreras avisan; el coche, no espera.
static func _paso_a_nivel(e: Enemy, a: Dictionary, at: Vector3, dir: Vector3) -> void:
	var l := C._lado(dir)
	for s: float in [-1.0, 1.0]:
		R._tira(e, a, 0.35, COCHE, at + dir * s * 2.9 + l * s * 4.0, l * -s, 8.0, 0.7, 0.4, {}, dir * -s)
	_pasa(e, a, 1.0, _recta(at - l * 6.0, l, 12.0), 2.4, 16.0, 0.95)

## Yacaré: la vía se abre en dos curvas, la mandíbula de arriba y la de abajo. Entre las curvas hay lugar hasta que cierra.
static func _dos_curvas(e: Enemy, a: Dictionary, o: Vector3, dir: Vector3, at: Vector3) -> void:
	var largo := maxf(V._flat(at - o).length() + 2.5, 6.0)
	var ya := {}
	var fin := 0.0
	for s: float in [-1.0, 1.0]:
		var via: Array[Vector3] = []
		for i in 6:
			via.append(o + dir * largo * i / 5.0 + C._lado(dir) * s * 2.7 * sin(PI * i / 5.0))
		fin = _pasa(e, a, 0.45, via, 1.4, 14.0, 0.65, ya)
	R._tira(e, a, fin + 0.35, COCHE, o + dir * largo * 0.2, dir, largo * 0.6, 3.0, 0.7)

extends RefCounted
## Caminar, correr, saltar y montar de cuerpo humano, por cinemática inversa: los pies pisan sin patinar, los brazos
## acompañan al paso contrario y las palmas miran al cuerpo. Reemplaza a los clips de KayKit, hechos para muñecos cabezones.
## Frente = -Z. Cada pose se arma como giros globales desde el reposo en T.

const PASO := 1.0 / 30.0
## Metros por ciclo (dos pasos) para una pierna de 0,86 m. Los lee PlayerBody: si cambian acá, cambian allá.
const CAMINA := 1.5
const CORRE := 3.2
const PIERNA := 0.86

var skel: Skeleton3D
var ix := {}
var rest := {} ## hueso -> Transform3D global de reposo
var giro := {} ## hueso -> Basis global desde el reposo
var cadera := Vector3.ZERO
var pierna := 0.0
const ALTO_APOYO := 0.76 ## a qué parte del alto del hombro va el puño en el bastón (npcs.py, `clava`)
const RIENDAS := Vector2(1.07, -0.33) ## montado: alto y adelanto de los puños
const ATRAS_SILLA := 0.88 ## sentado, la cadera queda en la silla que tiene detrás (NpcSeat.FORWARD)
static var _capturas: Dictionary = {}
var suela := {} ## tobillo -> alto en reposo, largo hasta el metatarso y hasta el talón

func _init(s: Skeleton3D) -> void:
	skel = s
	for h: String in ["root", "hips", "spine", "chest", "head"]:
		ix[h] = skel.find_bone(h)
	for l: String in ["l", "r"]:
		for h: String in ["upperarm", "lowerarm", "wrist", "hand", "handslot", "upperleg", "lowerleg", "foot", "toes"]:
			var n := "%s.%s" % [h, l]
			ix[n] = skel.find_bone(n) if skel.find_bone(n) >= 0 else skel.find_bone(n.replace(".", "_"))
	for h: String in ix:
		var g := skel.get_bone_rest(ix[h])
		var p := skel.get_bone_parent(ix[h])
		while p >= 0:
			g = skel.get_bone_rest(p) * g
			p = skel.get_bone_parent(p)
		rest[h] = g
	pierna = rest["upperleg.l"].origin.distance_to(rest["lowerleg.l"].origin) + rest["lowerleg.l"].origin.distance_to(rest["foot.l"].origin)
	suela = {"alto": rest["foot.l"].origin.y, "punta": absf(rest["toes.l"].origin.z - rest["foot.l"].origin.z), "talon": 0.06}

func escala() -> float:
	return pierna / PIERNA

# ---------------- clips ----------------

## fases: t en [0,1). La pierna derecha va medio ciclo después.
func camina(largo: float, apoyo := "") -> Animation:
	var zancada := CAMINA * escala()
	return _grabar(largo, func(t: float) -> void:
		var o := TAU * t
		cadera = Vector3(0.018 * sin(o + 0.4), -0.022 + 0.016 * cos(2.0 * o + PI * 0.9), 0)
		giro.hips = Basis(Vector3.UP, 0.10 * cos(o)) * Basis(Vector3.BACK, 0.035 * sin(o))
		giro.spine = Basis(Vector3.UP, 0.02 * cos(o)) * Basis(Vector3.RIGHT, -0.02)
		giro.chest = Basis(Vector3.UP, -0.09 * cos(o)) * Basis(Vector3.RIGHT, -0.03)
		giro.head = Basis(Vector3.RIGHT, -0.01 + 0.012 * cos(2.0 * o))
		for l: String in ["l", "r"]:
			_pierna(l, _pie(fposmod(t + (0.0 if l == "l" else 0.5), 1.0), 0.62, zancada, 0.0, 0.10, 0.03, 0.30, 0.65))
			var w := cos(o + (PI if l == "l" else 0.0))
			if l == apoyo:
				_apoya(l, Vector3(0, 0.012 * maxf(0.0, w), -0.06 * w))
			else:
				_brazo(l, 0.03 + 0.36 * w, 0.24 + 0.15 * maxf(w, 0.0), 0.10), apoyo)

func corre(largo: float) -> Animation:
	var zancada := CORRE * escala()
	return _grabar(largo, func(t: float) -> void:
		var o := TAU * t
		cadera = Vector3(0.012 * sin(o + 0.4), -0.055 - 0.032 * cos(2.0 * (o - TAU * 0.17)), 0)
		giro.hips = Basis(Vector3.UP, 0.13 * cos(o)) * Basis(Vector3.RIGHT, -0.12)
		giro.spine = Basis(Vector3.RIGHT, -0.16)
		giro.chest = Basis(Vector3.UP, -0.17 * cos(o)) * Basis(Vector3.RIGHT, -0.19)
		giro.head = Basis(Vector3.RIGHT, -0.05)
		for l: String in ["l", "r"]:
			_pierna(l, _pie(fposmod(t + (0.0 if l == "l" else 0.5), 1.0), 0.34, zancada, 0.13, 0.40, 0.20, 0.38, 1.05))
			var w := cos(o + 0.25 + (PI if l == "l" else 0.0))
			_brazo(l, -0.12 + 0.66 * w, 1.45 + 0.22 * w, 0.16, -0.22 * maxf(w, 0.0)), "")

## En el aire: una rodilla arriba, la otra pierna larga, los brazos un poco abiertos para el equilibrio.
func salta() -> Animation:
	return _grabar(0.8, func(t: float) -> void:
		var s := sin(TAU * t)
		cadera = Vector3(0, 0.02 * s, 0)
		giro.hips = Basis(Vector3.RIGHT, -0.08)
		giro.spine = Basis(Vector3.RIGHT, -0.10)
		giro.chest = Basis(Vector3.RIGHT, -0.12)
		giro.head = Basis(Vector3.RIGHT, 0.02)
		var y: float = suela.alto
		_pierna("r", [Vector3(0, y + 0.30 + 0.02 * s, -0.16), -0.35, 0.1])
		_pierna("l", [Vector3(0, y + 0.13 - 0.02 * s, 0.22), -0.85, 0.25])
		_brazo("l", 0.55 + 0.05 * s, 0.75, 0.42)
		_brazo("r", 0.18 - 0.05 * s, 0.85, 0.42), "")

## A horcajadas. `ancho`: medio lomo del animal; `alto_pie`: cuánto cuelga el pie bajo la cadera. `salto`: 0 al paso, 1 al galope.
func monta(ancho: float, alto_pie: float, adelante: float, galope := 0.0, largo := 1.6) -> Animation:
	return _grabar(largo, func(t: float) -> void:
		var s := sin(TAU * t * (2.0 if galope <= 0.0 else 1.0))
		var c := cos(TAU * t)
		cadera = Vector3(0, 0.004 * s + galope * 0.03 * (0.5 + 0.5 * s), 0)
		giro.hips = Basis(Vector3.RIGHT, 0.10 - galope * (0.14 + 0.07 * s))
		giro.spine = Basis(Vector3.RIGHT, 0.0 - galope * (0.24 - 0.05 * s))
		giro.chest = Basis(Vector3.RIGHT, -0.05 + 0.012 * s - galope * (0.30 - 0.06 * c))
		giro.head = Basis(Vector3.RIGHT, -0.02 - galope * 0.08)
		for l: String in ["l", "r"]:
			var sx := signf(rest["foot." + l].origin.x)
			var pie := Vector3(sx * ancho, rest.hips.origin.y - alto_pie, -adelante + galope * 0.08)
			_pierna_en(l, pie, 0.16 - galope * 0.1, 0.0, Vector3(sx * 0.62, 0, -1).normalized())
			# Puños sobre las riendas, delante de la perilla; al galope acompañan el cabeceo.
			_empuna(l, Vector3(sx * 0.085, RIENDAS.x + 0.006 * s + galope * 0.02 * c, RIENDAS.y - galope * (0.07 + 0.03 * c)), 0.55, -0.25), "")

# ---------------- captura de movimiento ----------------

## Un clip grabado (mocap.py): el torso y los brazos van como se movió la persona; la cadera sigue su peso y los pies quedan
## clavados al piso. `apoyo`: el lado que sostiene un bastón o una lanza. `asiento`: alto de la silla (0 = parado).
func captura(clip: String, apoyo := "", asiento := 0.0, abre := 0.0, calma := 1.0) -> Animation:
	if _capturas.is_empty():
		_capturas = JSON.parse_string(FileAccess.get_file_as_string("res://tools/arte/personajes/mocap.json"))
	var c: Dictionary = _capturas[clip]
	var n := int(c.n)
	var lugares: Dictionary = c.lugares
	var alto := -INF
	for k in n:
		alto = maxf(alto, float(lugares.hips[k * 3 + 1]))
	var firme := {} ## pie -> lugar medio, si no camina
	var medio := Vector3.ZERO
	for k in n:
		medio += _lugar(lugares.hips, k) / n
	for l: String in ["l", "r"]:
		var m := Vector3.ZERO
		for k in n:
			m += _lugar(lugares["foot." + l], k) / n
		firme[l] = m
	var firme_z: float = (firme.l.z + firme.r.z) * 0.5 * pierna
	return _grabar(float(c.largo), func(t: float) -> void:
		var at := t * n
		var a := int(at) % n
		var b := (a + 1) % n
		var w := at - floorf(at)
		var q := func(h: String) -> Quaternion:
			return _giro(c.giros[h], a).slerp(_giro(c.giros[h], b), w)
		giro.hips = Basis(Quaternion.IDENTITY.slerp(q.call("hips"), 0.4)) # inclinada de más, los muslos atraviesan la falda
		for h: String in ["spine", "chest"]:
			giro[h] = Basis(Quaternion.IDENTITY.slerp(q.call(h), 0.85 * calma))
		giro.head = Basis(Quaternion.IDENTITY.slerp(q.call("head"), 0.6 * calma))
		var p: Vector3 = _lugar(lugares.hips, a).lerp(_lugar(lugares.hips, b), w)
		var tobillo: float = rest["foot.l"].origin.z
		if asiento > 0.0:
			cadera = Vector3((p.x - medio.x) * 0.3 * pierna, asiento + 0.09 - rest.hips.origin.y, ATRAS_SILLA)
			giro.hips = Basis(Vector3.RIGHT, 0.06) * Basis(Quaternion.IDENTITY.slerp(q.call("hips"), 0.25))
		else:
			cadera = Vector3(p.x * pierna, (p.y - alto) * pierna * 0.35 - 0.012, (p.z - medio.z) * pierna * 0.8 + firme_z + tobillo - rest.hips.origin.z - 0.02)
			cadera.y = maxf(cadera.y, -0.05)
		for l: String in ["l", "r"]: # que las dos piernas lleguen al piso
			var s := signf(rest["foot." + l].origin.x)
			var f: Vector3 = firme[l] * pierna
			if asiento <= 0.0:
				_baja_hasta(l, Vector3(s * clampf(absf(f.x), 0.085, 0.19), suela.alto, f.z + tobillo))
		for l: String in ["l", "r"]:
			var s := signf(rest["foot." + l].origin.x)
			var f: Vector3 = firme[l] * pierna
			var pie := Vector3(s * clampf(absf(f.x), 0.085, 0.19), suela.alto, f.z + tobillo)
			if asiento > 0.0:
				pie = Vector3(s * 0.13, suela.alto, ATRAS_SILLA - 0.46)
			var hacia := (Basis(q.call("foot." + l)) * Vector3.FORWARD).slide(Vector3.UP).normalized()
			var gira := clampf(atan2(-hacia.x, -hacia.z), -0.5, 0.5) if asiento <= 0.0 else -s * 0.12
			_pierna_en(l, pie, 0.0, 0.0, Basis(Vector3.UP, gira) * Vector3.FORWARD)
			if l == apoyo:
				_apoya(l, Vector3(0, 0, ATRAS_SILLA - 0.14) if asiento > 0.0 else Vector3.ZERO)
			elif clip == "martillo" and l == "r":
				_golpea(t)
			else:
				var fuera := Basis(Vector3.BACK, s * abre)
				giro["upperarm." + l] = fuera * Basis(q.call("upperarm." + l))
				giro["lowerarm." + l] = fuera * Basis(q.call("lowerarm." + l))
				_mano(l, fuera * Basis(q.call("hand." + l))), apoyo)

## Si el pie queda más lejos que la pierna estirada, baja la cadera lo que falte.
func _baja_hasta(l: String, tobillo: Vector3) -> void:
	var h: Vector3 = rest.hips.origin + cadera + giro.hips * (rest["upperleg." + l].origin - rest.hips.origin)
	var flat := Vector2(tobillo.x - h.x, tobillo.z - h.z).length()
	var alcance := sqrt(maxf(0.01, pow(pierna * 0.992, 2.0) - flat * flat))
	cadera.y -= maxf(0.0, h.y - tobillo.y - alcance)

## Martillazos sobre el yunque: sube sin apuro, cae de golpe y rebota apenas.
func _golpea(t: float) -> void:
	var u := fposmod(t * 2.0, 1.0)
	var k := smoothstep(0.0, 0.62, u) if u < 0.7 else 1.0 - pow(inverse_lerp(0.7, 0.84, minf(u, 0.84)), 2.0)
	k += 0.10 * sin(PI * clampf(inverse_lerp(0.84, 1.0, u), 0.0, 1.0))
	var hombro: Vector3 = rest["upperarm.r"].origin
	var s := signf(hombro.x)
	giro.chest = giro.chest * Basis(Vector3.RIGHT, 0.10 * k) * Basis(Vector3.UP, -s * 0.12 * k)
	var abajo := Vector3(s * 0.10, hombro.y * 0.72, -0.50)
	var arriba := Vector3(s * (absf(hombro.x) + 0.10), hombro.y * 1.06, -0.26)
	var meta := abajo.lerp(arriba, k) + Vector3(0, 0, -0.10 * sin(PI * k))
	_brazo_a("r", meta, Vector3(s * 0.8, -1.0, 0.4))
	giro["wrist.r"] = giro["lowerarm.r"]
	giro["hand.r"] = Basis(giro["lowerarm.r"].y.normalized() * s, 0.25 - 0.5 * k) * giro["lowerarm.r"]

func _lugar(d: Array, k: int) -> Vector3:
	return Vector3(d[k * 3], d[k * 3 + 1], d[k * 3 + 2])

func _giro(d: Array, k: int) -> Quaternion:
	return Quaternion(d[k * 4], d[k * 4 + 1], d[k * 4 + 2], d[k * 4 + 3]).normalized()

## La mano sigue al antebrazo: ni se quiebra ni se retuerce más de lo que puede una muñeca; la torsión la reparte.
func _mano(l: String, quiere: Basis) -> void:
	var ante: Basis = giro["lowerarm." + l]
	var rel := (ante.inverse() * quiere).get_rotation_quaternion()
	var angulo := rel.get_angle()
	if angulo > PI:
		angulo = TAU - angulo
	rel = Quaternion.IDENTITY.slerp(rel, minf(1.0, 0.45 / maxf(angulo, 0.001)))
	giro["wrist." + l] = ante * Basis(Quaternion.IDENTITY.slerp(rel, 0.5))
	giro["hand." + l] = ante * Basis(rel)

## El puño en un palo a plomo, adelante y a un costado. El palo es rígido con `handslot`, que no gira.
func _apoya(l: String, corre := Vector3.ZERO) -> void:
	var s := signf(rest["hand." + l].origin.x)
	var hombro: Vector3 = rest["upperarm." + l].origin
	var agarre := Vector3(s * (absf(hombro.x) + 0.13), hombro.y * ALTO_APOYO, -0.29) + corre
	_empuna(l, agarre, 0.35)

## El puño en `agarre`: dedos adelante (girados `gira` hacia adentro, inclinados `baja`), pulgar arriba, palma hacia adentro.
func _empuna(l: String, agarre: Vector3, gira: float, baja := 0.0) -> void:
	var s := signf(rest["hand." + l].origin.x)
	var mano := Basis(Vector3(0, 0, -s), Vector3(s, 0, 0), Vector3(0, -1, 0))
	mano = Basis(Vector3.UP, s * gira) * Basis(Vector3.RIGHT, baja) * mano
	var hueco: Vector3 = rest["handslot." + l].origin - rest["hand." + l].origin
	_brazo_a(l, agarre - mano * hueco, Vector3(s * 0.45, -1.0, 0.5))
	giro["hand." + l] = mano
	var ante: Basis = giro["lowerarm." + l]
	giro["wrist." + l] = Basis(ante.get_rotation_quaternion().slerp(mano.get_rotation_quaternion(), 0.5))

## Brazo por cinemática inversa: la muñeca en `meta`, el codo hacia `polo`.
func _brazo_a(l: String, meta: Vector3, polo: Vector3) -> void:
	var tronco: Basis = giro.chest
	var cuello: Vector3 = rest.hips.origin + cadera + giro.hips * (rest.spine.origin - rest.hips.origin)
	cuello += giro.spine * (rest.chest.origin - rest.spine.origin)
	var h: Vector3 = cuello + tronco * (rest["upperarm." + l].origin - rest.chest.origin)
	var a: float = rest["upperarm." + l].origin.distance_to(rest["lowerarm." + l].origin)
	var b: float = rest["lowerarm." + l].origin.distance_to(rest["hand." + l].origin)
	var d := meta - h
	var largo := clampf(d.length(), absf(a - b) + 0.02, (a + b) * 0.995)
	d = d.normalized()
	var angulo := acos(clampf((a * a + largo * largo - b * b) / (2.0 * a * largo), -1.0, 1.0))
	var eje := d.cross(polo.slide(d).normalized()).normalized()
	var arriba := d.rotated(eje, angulo)
	var ante := (d * largo - arriba * a).normalized()
	var s := signf(rest["hand." + l].origin.x)
	var bis := arriba.cross(ante)
	bis = bis.normalized() if bis.length() > 0.02 else -eje
	giro["upperarm." + l] = _hueso(arriba, bis) * _hueso(Vector3(s, 0, 0), Vector3(0, s, 0)).inverse()
	giro["lowerarm." + l] = _hueso(ante, bis) * _hueso(Vector3(s, 0, 0), Vector3(0, s, 0)).inverse()

func _hueso(dir: Vector3, bisagra: Vector3) -> Basis:
	var z := bisagra.slide(dir).normalized()
	return Basis(dir, z, dir.cross(z))

# ---------------- piezas ----------------

## Dónde va el tobillo (respecto de la vertical de la cadera), cuánto se inclina la planta y los dedos.
func _pie(f: float, apoya: float, zancada: float, atras: float, talon: float, rodilla: float, punta: float, empuja: float) -> Array:
	var a := zancada * apoya * 0.5
	var y: float = suela.alto
	if f < apoya:
		var u := f / apoya
		var z := lerpf(-a, a, u) + atras
		if u < 0.16: # apoya el talón
			var p := punta * (1.0 - smoothstep(0.0, 0.16, u))
			return [Vector3(0, y + suela.talon * sin(p) * 0.6, z), p, 0.0]
		var q := empuja * smoothstep(0.52, 1.0, u) # despega: gira sobre el metatarso y los dedos quedan en el piso
		return [Vector3(0, y * cos(q) + suela.punta * sin(q), z - suela.punta * (1.0 - cos(q)) * 0.5), -q, q]
	var v := (f - apoya) / (1.0 - apoya)
	var alza: float = y * cos(empuja) + suela.punta * sin(empuja) - y
	var e := v * v * (3.0 - 2.0 * v)
	var alto := alza * (1.0 - smoothstep(0.0, 0.5, v)) + talon * sin(PI * pow(v, 0.72)) + rodilla * sin(PI * v) * v
	return [Vector3(0, y + alto, lerpf(a, -a, e) + atras), lerpf(-empuja - talon * 1.2 * sin(PI * v), punta, smoothstep(0.1, 0.95, v)), empuja * (1.0 - smoothstep(0.0, 0.3, v))]

func _pierna(l: String, p: Array) -> void:
	var pie: Vector3 = p[0]
	pie.x = rest["foot." + l].origin.x * 0.72
	_pierna_en(l, pie, p[1], p[2], Vector3(signf(pie.x) * 0.05, 0, -1).normalized())

func _pierna_en(l: String, tobillo: Vector3, planta: float, dedos: float, rodilla: Vector3) -> void:
	var g: Basis = giro.hips
	var h: Vector3 = rest.hips.origin + cadera + g * (rest["upperleg." + l].origin - rest.hips.origin)
	var a: float = rest["upperleg." + l].origin.distance_to(rest["lowerleg." + l].origin)
	var b: float = rest["lowerleg." + l].origin.distance_to(rest["foot." + l].origin)
	var d := tobillo - h
	var largo := clampf(d.length(), absf(a - b) + 0.01, (a + b) * 0.998)
	d = d.normalized()
	var angulo := acos(clampf((a * a + largo * largo - b * b) / (2.0 * a * largo), -1.0, 1.0))
	var eje := d.cross(rodilla).normalized()
	var muslo := d.rotated(eje, angulo)
	var canilla := (h + d * largo - (h + muslo * a)).normalized()
	giro["upperleg." + l] = _marco(muslo, eje) * _marco((rest["lowerleg." + l].origin - rest["upperleg." + l].origin).normalized(), Vector3.RIGHT).inverse()
	giro["lowerleg." + l] = _marco(canilla, eje) * _marco((rest["foot." + l].origin - rest["lowerleg." + l].origin).normalized(), Vector3.RIGHT).inverse()
	var rumbo := Basis(Vector3.UP, atan2(-rodilla.x, -rodilla.z) * 0.6)
	giro["foot." + l] = rumbo * Basis(Vector3.RIGHT, planta)
	giro["toes." + l] = rumbo * Basis(Vector3.RIGHT, planta + dedos)

## y a lo largo del hueso, x el eje de la bisagra.
func _marco(dir: Vector3, bisagra: Vector3) -> Basis:
	var y := -dir
	var x := bisagra.slide(y).normalized()
	return Basis(x, y, x.cross(y))

## adelante: ángulo del brazo; codo: flexión; abre: separación del cuerpo; cruza: el antebrazo hacia el centro.
func _brazo(l: String, adelante: float, codo: float, abre: float, cruza := 0.0) -> void:
	var s := signf(rest["hand." + l].origin.x)
	var tronco: Basis = giro.chest
	var baja := Basis(Vector3.BACK, -s * PI / 2.0)
	var br := tronco * Basis(Vector3.BACK, s * abre) * Basis(Vector3.RIGHT, adelante) * baja
	var ab := tronco * Basis(Vector3.BACK, s * abre * 0.6) * Basis(Vector3.UP, -s * cruza) * Basis(Vector3.RIGHT, adelante + codo) * baja
	giro["upperarm." + l] = br
	giro["lowerarm." + l] = ab
	giro["wrist." + l] = ab
	giro["hand." + l] = ab * Basis(Vector3.BACK, -s * 0.09)

func _grabar(largo: float, pose: Callable, apoyo: String) -> Animation:
	var a := Animation.new()
	a.length = largo
	a.loop_mode = Animation.LOOP_LINEAR
	var ruta: String = skel.get_meta(&"ruta")
	var pistas := {}
	for h: String in ix:
		pistas[h] = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(pistas[h], "%s:%s" % [ruta, skel.get_bone_name(ix[h])])
	var lugar := a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(lugar, "%s:%s" % [ruta, skel.get_bone_name(ix.hips)])
	var n := maxi(8, roundi(largo / PASO))
	for k in n + 1:
		giro = {}
		pose.call(float(k % n) / n)
		var global := {}
		var at := largo * k / n
		for h: String in ix: # el orden de ix ya va de padres a hijos
			var p := skel.get_bone_parent(ix[h])
			var padre: Basis = Basis.IDENTITY if p < 0 else global[p]
			var reposo := (rest[h] as Transform3D).basis.orthonormalized()
			var g: Basis
			if giro.has(h):
				g = (giro[h] as Basis) * reposo
			else:
				g = padre * skel.get_bone_rest(ix[h]).basis.orthonormalized()
				var l := h.get_slice(".", 1)
				if h.begins_with("handslot"): # el mango queda en la palma como en reposo; el bastón o la lanza, parados
					g = reposo if l == apoyo else global[ix["hand." + l]] * (skel.get_meta(&"mango")[l] as Basis)
			global[ix[h]] = g
			a.rotation_track_insert_key(pistas[h], at, (padre.inverse() * g).get_rotation_quaternion())
		var r := skel.get_bone_rest(ix.hips)
		var arriba := (rest.root as Transform3D).affine_inverse() * ((rest.hips as Transform3D).origin + cadera)
		a.position_track_insert_key(lugar, at, arriba if skel.get_bone_parent(ix.hips) == ix.root else r.origin + cadera)
	return a

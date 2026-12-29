extends RefCounted
## Firmas del Guerrero: nada mágico. Acero, hierro, piedra, madera y tierra.
## Mallas y materiales en caché; el movimiento va por `tracks` del VfxNode.

const ACERO := Color(0.62, 0.66, 0.72)
const HIERRO := Color(0.3, 0.31, 0.34)
const PIEDRA := Color(0.42, 0.37, 0.31)
const TIERRA := Color(0.36, 0.27, 0.17)
const MADERA := Color(0.33, 0.2, 0.1)
const TELA := Color(0.5, 0.05, 0.04)
const HUESO := Color(0.8, 0.74, 0.6)
const BRONCE := Color(0.62, 0.45, 0.18)
const SANGRE := Color(0.45, 0.02, 0.02)

## Cuerpo principal | movimiento | material, por técnica.
const HUELLAS := [
	"arco diagonal|barrido|acero", "losas y rajas irregulares|hundimiento y salto|tierra", "cometa alzada|suben y frenan arriba|hierro y bronce",
	"cuña vertical y yelmo partido|caída y mitades que vuelan|acero", "dos cintas de acero|órbita continua y polvo que sube|acero", "arco raso invertido y cuñas de aire|barrido al revés|acero y aire",
	"rejas de arado|empujan hacia afuera dejando surcos|tierra", "tres planchas de torre|brotan del piso|hierro remachado", "pomo redondo y estrella|puntazo corto|bronce",
	"ocho hojas sueltas|órbita apuntando afuera|acero", "tres surcos dentados|arrastre hacia atrás|sangre", "falla con losas en fila|corre hacia adelante|tierra y piedra",
	"rodela con bollón|gira y traba|hierro y bronce", "cuchilla media luna|guillotina desde arriba|acero", "picas inclinadas en el borde|salen y entran|madera y acero",
	"tajo vertical y surco en V|parte el piso hacia adelante|acero y tierra", "anillos de aire dentados|estallido desde la boca|aire", "lajas de roca|suben del piso y se ensamblan|piedra",
	"bola de hierro con púas|desplome y cráter|hierro y piedra", "lanzas en un foso|estocadas verticales en oleadas|madera en pozo", "hoz a ras|barre los tobillos con faldón de polvo|acero y polvo",
	"estandartes de guerra|se clavan y flamean|tela y madera", "escudo gigante de tierra|emerge lento y pesado|piedra y hierro", "dos mazas enfrentadas|tenaza lateral|hierro y hueso",
	"cerca de cuchillas altas|giro a golpes con respiración|acero", "dos tajos en aspa|cruce en secuencia y destello|acero dorado", "dos hojas de escudo|portazo y aros de metal|hierro",
	"ronda de escudos clavados|caen y quedan plantados|madera y hierro", "mandoble colosal|cae de punta y queda|acero y grietas claras", "peñascos rodando|órbita a los tumbos|piedra"]

# [lado, prep pos, prep rot, golpe pos, golpe rot, torso, dedos] en coordenadas de mano derecha.
const GESTOS := [
	["r", Vector3(0.40, -0.02, -0.44), Vector3(14, -36, -58), Vector3(-0.22, -0.30, -0.52), Vector3(-92, 58, 40), Vector3(-0.1, 0.5, 0)],
	["pie", Vector3(0.30, -0.04, -0.46), Vector3(34, 6, 24), Vector3(0.30, -0.36, -0.52), Vector3(-44, 8, 30), Vector3(-0.3, 0, 0)],
	["escudo", Vector3(0.24, -0.34, -0.46), Vector3(-8, 24, 0), Vector3(0.14, -0.02, -0.52), Vector3(38, 30, 4), Vector3(0.12, 0, 0)],
	["r", Vector3(0.20, 0.12, -0.38), Vector3(58, 6, 2), Vector3(0.08, -0.34, -0.60), Vector3(-108, 4, 4), Vector3(-0.35, 0.1, 0)],
	["r", Vector3(0.44, -0.20, -0.40), Vector3(-78, -50, -40), Vector3(-0.30, -0.18, -0.54), Vector3(-88, 78, 60), Vector3(0, 1.1, 0)],
	["r", Vector3(-0.22, -0.24, -0.44), Vector3(-34, 58, 80), Vector3(0.48, -0.12, -0.48), Vector3(-70, -68, -52), Vector3(0, -0.6, 0)],
	["escudo", Vector3(0.36, -0.28, -0.34), Vector3(-6, 20, 14), Vector3(0.14, -0.20, -0.74), Vector3(0, -8, 4), Vector3(-0.3, -0.2, 0)],
	["escudo", Vector3(0.30, -0.44, -0.50), Vector3(-30, 30, 0), Vector3(0.10, -0.16, -0.60), Vector3(6, -20, 6), Vector3(-0.15, 0, 0)],
	["r", Vector3(0.28, -0.14, -0.34), Vector3(62, 10, 20), Vector3(0.10, -0.10, -0.66), Vector3(66, -6, 24), Vector3(-0.2, -0.35, 0)],
	["r", Vector3(0.46, -0.12, -0.44), Vector3(-60, -80, -70), Vector3(0.02, -0.14, -0.70), Vector3(-92, 10, -6), Vector3(0, 0.8, 0)],
	["r", Vector3(0.14, -0.06, -0.66), Vector3(-70, 10, -26), Vector3(0.34, -0.30, -0.34), Vector3(-50, -20, -38), Vector3(0.1, 0.3, 0)],
	["ambas", Vector3(0.18, 0.08, -0.40), Vector3(46, 4, 6), Vector3(0.10, -0.40, -0.54), Vector3(-126, 4, 4), Vector3(-0.45, 0, 0)],
	["escudo", Vector3(0.38, -0.18, -0.44), Vector3(0, 70, 30), Vector3(0.16, -0.16, -0.58), Vector3(0, 6, -10), Vector3(0, -0.3, 0)],
	["r", Vector3(0.34, 0.10, -0.36), Vector3(40, -20, -30), Vector3(0.16, -0.40, -0.56), Vector3(-118, -8, -14), Vector3(-0.4, 0.3, 0)],
	["r", Vector3(0.30, -0.36, -0.38), Vector3(-18, 6, 12), Vector3(0.22, -0.16, -0.72), Vector3(-82, 4, 8), Vector3(-0.15, 0.4, 0)],
	["r", Vector3(0.12, 0.10, -0.42), Vector3(50, 4, 0), Vector3(0.12, -0.28, -0.66), Vector3(-100, 4, 0), Vector3(-0.3, -0.05, 0)],
	["ambas", Vector3(0.22, -0.30, -0.42), Vector3(10, 10, 30), Vector3(0.42, -0.10, -0.46), Vector3(36, -30, -44), Vector3(0.28, 0, 0)],
	["escudo", Vector3(0.20, -0.40, -0.48), Vector3(-44, 10, 0), Vector3(0.20, -0.12, -0.50), Vector3(20, 40, 0), Vector3(0.1, 0.2, 0)],
	["r", Vector3(0.40, 0.06, -0.34), Vector3(30, -40, -46), Vector3(0.14, -0.38, -0.58), Vector3(-110, 14, 16), Vector3(-0.38, 0.45, 0)],
	["r", Vector3(0.24, 0.02, -0.46), Vector3(-160, 4, 8), Vector3(0.20, -0.34, -0.56), Vector3(-174, 4, 6), Vector3(-0.3, 0.15, 0)],
	["r", Vector3(0.44, -0.34, -0.44), Vector3(-84, -46, -30), Vector3(-0.26, -0.40, -0.52), Vector3(-104, 60, 30), Vector3(-0.42, 0.55, 0)],
	["ambas", Vector3(0.20, -0.24, -0.36), Vector3(20, 0, 10), Vector3(0.24, 0.08, -0.56), Vector3(24, -6, -8), Vector3(0.2, 0, 0)],
	["escudo", Vector3(0.28, -0.46, -0.42), Vector3(-50, 20, 6), Vector3(0.12, -0.06, -0.56), Vector3(12, 8, -6), Vector3(0.2, -0.15, 0)],
	["r", Vector3(0.40, -0.16, -0.40), Vector3(-20, -56, -84), Vector3(0.02, -0.20, -0.60), Vector3(-66, 40, 20), Vector3(-0.1, 0.65, 0)],
	["r", Vector3(0.10, -0.08, -0.40), Vector3(4, 40, 66), Vector3(0.40, -0.14, -0.58), Vector3(-10, -30, -20), Vector3(0, -0.8, 0)],
	["r", Vector3(0.34, 0.06, -0.46), Vector3(26, -30, -40), Vector3(-0.08, -0.24, -0.62), Vector3(-84, 44, 30), Vector3(-0.2, 0.4, 0)],
	["escudo", Vector3(0.40, -0.26, -0.40), Vector3(0, 50, 20), Vector3(0.06, -0.20, -0.66), Vector3(0, -30, -10), Vector3(-0.2, -0.5, 0)],
	["escudo", Vector3(0.22, -0.20, -0.42), Vector3(14, 10, 0), Vector3(0.18, -0.36, -0.50), Vector3(-26, 20, 8), Vector3(-0.22, 0.1, 0)],
	["ambas", Vector3(0.14, 0.14, -0.40), Vector3(172, 4, 0), Vector3(0.08, -0.22, -0.58), Vector3(178, 2, 0), Vector3(-0.3, 0, 0)],
	["pie", Vector3(0.42, -0.22, -0.38), Vector3(-30, -20, -60), Vector3(0.36, -0.06, -0.56), Vector3(-50, 30, 20), Vector3(0.18, 0.7, 0)]]

static var _mats := {}
static var _procesos := {}

static func huella(i: int) -> String:
	return HUELLAS[i]

static func _mat(nombre: String) -> ShaderMaterial:
	return VfxLib.mat("firma_" + nombre)

static func materiales() -> Array[Material]:
	return [_mat("acero"), _mat("solido"), _mat("grieta"), _mat("polvo")]

static func gesto(i: int, _spec: SpellSpec) -> Dictionary:
	var g: Array = GESTOS[i]
	var pos: Vector3 = g[3]
	var rot: Vector3 = g[4]
	return Firma.armar_gesto(g[0], [g[1], g[2]], [pos, rot],
		[pos + Vector3(-0.02, -0.03, 0.05), rot.lerp(g[2], 0.12)], g[5])

# =============================== mallas ===============================

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ua := Vector2.ZERO, ub := Vector2.ZERO, uc := Vector2.ZERO) -> void:
	for v: Array in [[a, ua], [b, ub], [c, uc]]:
		st.set_uv(v[1])
		st.add_vertex(v[0])

static func _cuad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ua := Vector2.ZERO, ub := Vector2.ZERO, uc := Vector2.ZERO, ud := Vector2.ZERO) -> void:
	_tri(st, a, b, c, ua, ub, uc)
	_tri(st, a, c, d, ua, uc, ud)

static func _malla(clave: String, armar: Callable) -> Mesh:
	return Firma.malla("guerrero/" + clave, func() -> Mesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		armar.call(st)
		return st.commit())

## Hoja curva acostada en XZ, de frente a -Z, radio exterior 1. `diente` la vuelve serrucho.
static func _arco(grados: float, ancho: float, diente := 0.0) -> Mesh:
	return _malla("arco%d_%d_%d" % [grados, ancho * 100, diente * 100], func(st: SurfaceTool) -> void:
		var n := 32
		var prev_in := Vector3.ZERO
		var prev_out := Vector3.ZERO
		for k in n + 1:
			var t := float(k) / n
			var a := deg_to_rad(grados) * (t - 0.5)
			var dir := Vector3(sin(a), 0.0, -cos(a))
			var w := ancho * pow(sin(PI * clampf(t, 0.02, 0.98)), 0.7)
			var out := dir * (1.0 - (diente if k % 2 else 0.0))
			var inner := dir * (1.0 - w)
			if k:
				var u := float(k - 1) / n
				_cuad(st, prev_in, prev_out, out, inner, Vector2(0, u), Vector2(1, u), Vector2(1, t), Vector2(0, t))
			prev_in = inner
			prev_out = out)

## Rajas en zigzag desde el centro hasta radio 1, con ramas.
static func _rajas(semilla: int, rayos: int, abanico: float, ancho: float) -> Mesh:
	return _malla("rajas%d_%d_%d_%d" % [semilla, rayos, abanico * 10, ancho * 1000], func(st: SurfaceTool) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = semilla
		for r in rayos:
			var a := abanico * ((r + 0.5) / rayos - 0.5) + rng.randf_range(-0.25, 0.25) * abanico / rayos
			var largo := rng.randf_range(0.72, 1.0) if rayos > 1 else 1.0
			var pts := PackedVector3Array([Vector3.ZERO])
			for k in range(1, 8):
				var d := largo * k / 7.0
				var giro := a + rng.randf_range(-0.2, 0.2)
				pts.append(Vector3(sin(giro) * d, 0.0, -cos(giro) * d))
			_tira(st, pts, ancho, 0.0, 1.0)
			# rama
			var j := rng.randi_range(2, 4)
			var lado := a + (0.8 if r % 2 else -0.8)
			var punta := pts[j] + Vector3(sin(lado), 0.0, -cos(lado)) * 0.25 * largo
			var codo := pts[j].lerp(punta, 0.5) + Vector3(rng.randf_range(-0.05, 0.05), 0.0, rng.randf_range(-0.05, 0.05))
			_tira(st, PackedVector3Array([pts[j], codo, punta]), ancho * 0.55, float(j) / 7.0, float(j) / 7.0 + 0.3))

static func _tira(st: SurfaceTool, pts: PackedVector3Array, ancho: float, desde: float, hasta: float) -> void:
	var prev_a := Vector3.ZERO
	var prev_b := Vector3.ZERO
	var prev_u := 0.0
	for k in pts.size():
		var t := float(k) / (pts.size() - 1)
		var dir := (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]).normalized()
		var lado := Vector3(-dir.z, 0.0, dir.x) * ancho * (1.0 - t * 0.85)
		var u := lerpf(desde, hasta, t)
		if k:
			_cuad(st, prev_a, prev_b, pts[k] + lado, pts[k] - lado, Vector2(0, prev_u), Vector2(1, prev_u), Vector2(1, u), Vector2(0, u))
		prev_a = pts[k] - lado
		prev_b = pts[k] + lado
		prev_u = u

## Chapa de polígono convexo en el plano XY (mira a +Z) con espesor.
static func _placa(clave: String, puntos: PackedVector2Array, espesor: float) -> Mesh:
	return _malla("placa_" + clave, func(st: SurfaceTool) -> void:
		var n := puntos.size()
		var medio := Vector2.ZERO
		for p in puntos:
			medio += p / n
		var z := espesor * 0.5
		for k in n:
			var a := puntos[k]
			var b := puntos[(k + 1) % n]
			_tri(st, Vector3(medio.x, medio.y, z * 2.2), Vector3(a.x, a.y, z), Vector3(b.x, b.y, z))
			_tri(st, Vector3(medio.x, medio.y, -z), Vector3(b.x, b.y, -z), Vector3(a.x, a.y, -z))
			_cuad(st, Vector3(a.x, a.y, z), Vector3(a.x, a.y, -z), Vector3(b.x, b.y, -z), Vector3(b.x, b.y, z)))

static func _cometa() -> Mesh:
	return _placa("cometa", PackedVector2Array([Vector2(-0.5, 0.55), Vector2(0.0, 0.68), Vector2(0.5, 0.55), Vector2(0.42, -0.1), Vector2(0.0, -0.8), Vector2(-0.42, -0.1)]), 0.09)

static func _torre() -> Mesh:
	return _placa("torre", PackedVector2Array([Vector2(-0.42, 0.0), Vector2(0.42, 0.0), Vector2(0.45, 1.35), Vector2(0.2, 1.55), Vector2(-0.2, 1.55), Vector2(-0.45, 1.35)]), 0.1)

static func _disco(lados: int) -> Mesh:
	var pts := PackedVector2Array()
	for k in lados:
		pts.append(Vector2.from_angle(TAU * k / lados) * 0.5)
	return _placa("disco%d" % lados, pts, 0.08)

static func _estrella(puntas: int) -> Mesh:
	return _malla("estrella%d" % puntas, func(st: SurfaceTool) -> void:
		for k in puntas * 2:
			var a := Vector2.from_angle(TAU * k / (puntas * 2)) * (1.0 if k % 2 == 0 else 0.3)
			var b := Vector2.from_angle(TAU * (k + 1) / (puntas * 2)) * (0.3 if k % 2 == 0 else 1.0)
			_tri(st, Vector3.ZERO, Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0)))

## Hoja de espada: empuñadura en el origen, punta en +Y = 1.
static func _hoja(ancho: float) -> Mesh:
	return _placa("hoja%d" % int(ancho * 100), PackedVector2Array([Vector2(-ancho, 0.12), Vector2(ancho, 0.12), Vector2(ancho * 0.8, 0.82), Vector2(0.0, 1.0), Vector2(-ancho * 0.8, 0.82)]), ancho * 0.35)

static func _losa() -> Mesh:
	return _placa("losa", PackedVector2Array([Vector2(-0.5, -0.3), Vector2(0.1, -0.5), Vector2(0.55, -0.15), Vector2(0.35, 0.45), Vector2(-0.4, 0.35)]), 0.28)

static func _cubo() -> Mesh:
	return VfxLib.mesh(&"box")

static func _roca() -> Mesh:
	return VfxLib.mesh(&"rock")

## Asta con punta, base en el origen, alto 1.
static func _pica() -> Mesh:
	return _malla("pica", func(st: SurfaceTool) -> void:
		var perfil := [Vector2(0.022, 0.0), Vector2(0.022, 0.72), Vector2(0.06, 0.78), Vector2(0.0, 1.0)]
		for k in 6:
			var a := Vector2.from_angle(TAU * k / 6.0)
			var b := Vector2.from_angle(TAU * (k + 1) / 6.0)
			for j in perfil.size() - 1:
				var p: Vector2 = perfil[j]
				var q: Vector2 = perfil[j + 1]
				_cuad(st, Vector3(a.x * p.x, p.y, a.y * p.x), Vector3(b.x * p.x, p.y, b.y * p.x),
					Vector3(b.x * q.x, q.y, b.y * q.x), Vector3(a.x * q.x, q.y, a.y * q.x)))

# =============================== piezas ===============================

static func _t(pos: Vector3, escala := Vector3.ONE, euler := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(euler) * Basis.from_scale(escala), pos)

static func _solido(padre: Node3D, mesh: Mesh, color: Color, xform: Transform3D, metal := 0.0) -> MeshInstance3D:
	return Firma.pieza(padre, mesh, _mat("solido"), xform, {&"tinte": color, &"metal": metal})

static func _metal(padre: Node3D, mesh: Mesh, color: Color, xform: Transform3D) -> MeshInstance3D:
	return _solido(padre, mesh, color, xform, 0.8)

## Grupo vacío para mover varias piezas juntas.
static func _grupo(padre: Node3D, pos := Vector3.ZERO) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	padre.add_child(g)
	return g

## 0..1 con frenada fuerte.
static func _sale(age: float, dur: float, espera := 0.0) -> float:
	return 1.0 - pow(1.0 - clampf((age - espera) / dur, 0.0, 1.0), 3.0)

## Filo que recorre un arco: avanza en `dur` y deja `cola`.
static func _tajo(n: VfxNode, padre: Node3D, mesh: Mesh, xform: Transform3D, dur: float, color := ACERO, espera := 0.0, cola := 0.75) -> MeshInstance3D:
	var mi := Firma.pieza(padre, mesh, _mat("acero"), xform, {&"tinte": color, &"avance": 0.0, &"cola": cola})
	n.tracks.append(func(age: float, _d: float) -> void:
		var k := clampf((age - espera) / dur, 0.0, 2.2)
		mi.visible = k > 0.0 and k < 1.0 + cola
		mi.set_instance_shader_parameter(&"avance", k))
	return mi

## Raja en el piso que se abre hacia afuera.
static func _grieta(n: VfxNode, padre: Node3D, mesh: Mesh, xform: Transform3D, dur: float, espera := 0.0, color := TIERRA) -> MeshInstance3D:
	var mi := Firma.pieza(padre, mesh, _mat("grieta"), xform, {&"tinte": color, &"avance": 0.0})
	n.tracks.append(func(age: float, _d: float) -> void:
		mi.set_instance_shader_parameter(&"avance", _sale(age, dur, espera) * 1.02))
	return mi

## Cascotes que saltan, caen y quedan.
static func _cascotes(n: VfxNode, pos: Vector3, cuantos: int, radio: float, alto: float, lado: float, color := PIEDRA, mesh: Mesh = null, semilla := 1, espera := 0.0, dir := Vector3.ZERO) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var g := _grupo(n, pos)
	var piezas: Array[Array] = []
	for k in cuantos:
		var a := TAU * (k + rng.randf()) / cuantos
		var fuera := Vector3(cos(a), 0.0, sin(a))
		var vel := (fuera * radio * rng.randf_range(0.5, 1.6) + dir * radio * 1.5) + Vector3.UP * alto * rng.randf_range(2.6, 4.6)
		var mi := _solido(g, mesh if mesh else _roca(), color, _t(fuera * radio * rng.randf_range(0.1, 0.45), Vector3.ONE * lado * rng.randf_range(0.5, 1.3)))
		mi.visible = false
		piezas.append([mi, mi.position, vel, Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf_range(-12.0, 12.0), mi.basis])
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := age - espera
		if t < 0.0:
			return
		for p: Array in piezas:
			var mi: MeshInstance3D = p[0]
			var v: Vector3 = p[2]
			var vuelo := minf(t, v.y / 7.0)
			mi.visible = true
			mi.basis = Basis(p[3] as Vector3, float(p[4]) * vuelo) * (p[5] as Basis)
			mi.position = (p[1] as Vector3) + v * vuelo + Vector3.DOWN * 7.0 * vuelo * vuelo)

## Nube de tierra. aro > 0: nace en un anillo de ese radio. `empuje` hacia afuera, `sube` en Y.
static func _polvo(n: Node3D, pos: Vector3, aro: float, cuantas: int, empuje: float, sube: float, tam: float, golpe := true, color := Color(0.42, 0.33, 0.22)) -> GPUParticles3D:
	var clave := "%.2f/%.2f/%.2f/%.3f/%s/%s" % [aro, empuje, sube, tam, golpe, color.to_html()]
	if not _procesos.has(clave):
		var m := ParticleProcessMaterial.new()
		if aro > 0.3:
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			m.emission_ring_axis = Vector3.UP
			m.emission_ring_radius = aro
			m.emission_ring_inner_radius = aro * 0.7
			m.emission_ring_height = 0.05
		else:
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = maxf(aro, 0.02)
		m.spread = 180.0
		m.flatness = 0.85
		m.initial_velocity_min = empuje * 0.2
		m.initial_velocity_max = empuje
		m.damping_min = empuje * 1.2
		m.damping_max = empuje * 2.0
		m.gravity = Vector3(0.0, sube, 0.0)
		m.angle_max = 360.0
		m.scale_min = tam * 0.6
		m.scale_max = tam * 1.3
		var curva := Curve.new()
		curva.max_value = 2.0
		curva.add_point(Vector2(0.0, 0.4))
		curva.add_point(Vector2(1.0, 1.5))
		var ct := CurveTexture.new()
		ct.curve = curva
		m.scale_curve = ct
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.1, 1.0])
		grad.colors = PackedColorArray([Color(color, 0.0), Color(color, 0.7), Color(color.darkened(0.3), 0.0)])
		var gt := GradientTexture1D.new()
		gt.gradient = grad
		m.color_ramp = gt
		var q := QuadMesh.new()
		q.size = Vector2(2, 2)
		q.material = _mat("polvo")
		_procesos[clave] = [m, q]
	var par: Array = _procesos[clave]
	var g := GPUParticles3D.new()
	g.process_material = par[0]
	g.draw_pass_1 = par[1]
	g.amount = maxi(2, roundi(cuantas * VfxLib.particle_factor()))
	g.lifetime = 0.9 if golpe else 0.7
	g.one_shot = golpe
	g.explosiveness = 0.9 if golpe else 0.0
	g.fixed_fps = 30
	g.local_coords = true
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var alcance := aro + empuje + 2.0
	g.visibility_aabb = AABB(Vector3.ONE * -alcance, Vector3.ONE * alcance * 2.0)
	g.position = pos
	n.add_child(g)
	VfxParticles._budget(g, VfxParticles._priority(n))
	return g

static func _chispas(n: Node3D, pos: Vector3, cuantas: float, tam := 0.05, dir := Vector3.UP, abre := 180.0) -> void:
	VfxParticles.add(n, &"sparks", &"fuego", tam / 0.05, 0.05, cuantas, true, pos, {"dir": dir, "spread": abre})

## Aro de aire o de metal que se abre en el plano XZ de `padre`.
static func _aro(n: VfxNode, padre: Node3D, pos: Vector3, desde: float, hasta: float, dur: float, color: Color, espera := 0.0, ancho := 0.07, diente := 0.0, euler := Vector3.ZERO) -> void:
	var g := _grupo(padre, pos)
	g.rotation = euler
	var mi := Firma.pieza(g, _arco(360.0, ancho, diente), _mat("acero"), Transform3D.IDENTITY, {&"tinte": color, &"avance": 1.0, &"cola": 1.4})
	n.tracks.append(func(age: float, _d: float) -> void:
		var k := _sale(age, dur, espera)
		g.visible = age >= espera and age < espera + dur * 1.5
		g.scale = Vector3.ONE * lerpf(desde, hasta, k)
		mi.set_instance_shader_parameter(&"cola", lerpf(1.4, 0.55, k)))

static func _golpe(spec: SpellSpec, pos: Vector3, vida: float, dir := Vector3.FORWARD) -> VfxNode:
	var n := Firma.nuevo(spec, pos, vida, vida * 0.35)
	n.global_basis = Firma.rumbo(dir)
	return n

## Hacia dónde mira quien lanza (los estallidos no traen dirección).
static func _frente() -> Vector3:
	var cam := (Engine.get_main_loop() as SceneTree).root.get_camera_3d()
	if cam == null:
		return Vector3.FORWARD
	var f := -cam.global_basis.z
	f.y = 0.0
	return f.normalized() if f.length_squared() > 0.001 else Vector3.FORWARD

## Maestría y especialización suman un detalle, sin cambiar la figura.
static func _maestria(n: VfxNode, spec: SpellSpec, pos: Vector3, radio: float) -> void:
	for k in spec.mastery: # I..III: tachas de bronce que saltan
		_cascotes(n, pos, 3 + k, radio * (0.3 + 0.2 * k), 0.8 + 0.3 * k, 0.035, BRONCE, _cubo(), 40 + k, 0.05 * k)
	if spec.path == "Berserker":
		_chispas(n, pos + Vector3.UP * 0.2, 0.8, 0.07)
	elif spec.path == "Centinela":
		_aro(n, n, pos + Vector3.UP * 0.06, radio * 0.2, radio * 0.55, 0.4, HIERRO, 0.1, 0.12, 0.3)

# =============================== salida (tajos y golpes frontales) ===============================

static func salida(i: int, spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	var f := Firma.rumbo(dir)
	var suelo := Firma.piso(desde)
	var cuerpo := desde - f * Vector3(0, 0, -0.5) # el que pega está atrás de la boca de salida
	var pecho := cuerpo + Vector3.DOWN * 0.3
	var r := clampf(spec.range, 2.2, 4.0) * 0.82
	var n := _golpe(spec, pecho, 0.8, dir)
	var piso_local := suelo.y - pecho.y + 0.03
	_maestria(n, spec, Vector3(0, piso_local, -r * 0.6), 0.9)
	match i:
		0: # un arco diagonal limpio, de arriba derecha a abajo izquierda
			_tajo(n, n, _arco(150, 0.34), _t(Vector3.ZERO, Vector3(-r, r, r), Vector3(0, 0, 0.6)), 0.16)
		3: # cuña vertical que cae de arriba
			_tajo(n, n, _arco(130, 0.5), _t(Vector3(0, 0.1, 0), Vector3.ONE * r, Vector3(0, 0, -PI / 2)), 0.14, ACERO, 0.02, 0.45)
			var cuna := _metal(n, _hoja(0.16), ACERO, _t(Vector3(0, 1.8, -r * 0.85), Vector3.ONE * 0.9, Vector3(PI, 0, 0)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var k := clampf(age / 0.14, 0.0, 1.0)
				cuna.position.y = lerpf(1.8, piso_local + 1.0, k * k)
				cuna.visible = age < 0.3)
		5: # revés: barre raso al otro lado y empuja cuñas de aire
			_tajo(n, n, _arco(190, 0.22), _t(Vector3(0, -0.15, 0), Vector3.ONE * r, Vector3(0, 0, -0.08)), 0.15, Color(0.75, 0.8, 0.9))
			for k in 3:
				var ala := _grupo(n, Vector3(0.45 * (k - 1), -0.2 + 0.12 * k, -r * 0.7))
				_tajo(n, ala, _arco(70, 0.3), _t(Vector3.ZERO, Vector3.ONE * 0.6), 0.1, Color(0.8, 0.82, 0.85), 0.06 + 0.03 * k)
				n.tracks.append(func(age: float, _d: float) -> void:
					ala.position.z = -r * 0.7 - _sale(age, 0.45, 0.06) * 1.6)
		8: # pomo: puntazo corto y romo
			var pomo := _grupo(n, Vector3(0.25, 0.05, -0.6))
			_metal(pomo, VfxLib.mesh(&"ico"), BRONCE, _t(Vector3.ZERO, Vector3.ONE * 0.16))
			_solido(pomo, _cubo(), MADERA, _t(Vector3(0, -0.1, 0.22), Vector3(0.05, 0.05, 0.2), Vector3(-0.4, 0, 0)))
			n.tracks.append(func(age: float, _d: float) -> void:
				pomo.position.z = -0.6 - sin(PI * clampf(age / 0.26, 0.0, 1.0)) * (r - 0.9)
				pomo.visible = age < 0.28)
		10: # tres surcos dentados que se arrastran hacia atrás
			for k in 3:
				var g := _grupo(n, Vector3(0.28 * (k - 1), 0.1 - 0.06 * absf(k - 1), 0))
				_tajo(n, g, _arco(80, 0.14, 0.09), _t(Vector3.ZERO, Vector3.ONE * r, Vector3(0, 0, -0.95)), 0.2, SANGRE.lightened(0.25), 0.02 * k, 0.6)
				n.tracks.append(func(age: float, _d: float) -> void:
					g.position.z = _sale(age, 0.4, 0.14) * 1.1)
		13: # guillotina: media luna de verdugo cae desde arriba
			var cae := _grupo(n, Vector3(0, 2.4, -r * 0.8))
			_metal(cae, _arco(150, 0.62), ACERO, _t(Vector3(0, -0.55, 0), Vector3.ONE * 1.1, Vector3(-PI / 2, 0, 0)))
			_solido(cae, _cubo(), MADERA, _t(Vector3(0, 0.95, 0), Vector3(0.05, 0.75, 0.05)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var k := clampf((age - 0.04) / 0.13, 0.0, 1.0)
				cae.position.y = lerpf(2.4, piso_local + 1.2, k * k * k)
				cae.visible = age < 0.6)
			_grieta(n, n, _rajas(13, 1, 0.1, 0.05), _t(Vector3(0, piso_local, -r * 0.25), Vector3(1, 1, r * 1.2)), 0.12, 0.16, HIERRO)
		15: # hender: tajo vertical y surco en V que se abre adelante
			_tajo(n, n, _arco(150, 0.28), _t(Vector3(0, 0.15, 0), Vector3.ONE * r, Vector3(0, 0, -PI / 2)), 0.13)
			for s: float in [-1.0, 1.0]:
				_grieta(n, n, _rajas(15, 1, 0.1, 0.07), _t(Vector3(0, piso_local, -0.6), Vector3(spec.range, 1, spec.range), Vector3(0, s * 0.13, 0)), 0.22, 0.1)
				for k in 3:
					var losa := _solido(n, _losa(), TIERRA, _t(Vector3(s * (0.16 + 0.09 * k), piso_local - 0.3, -1.1 - k * 0.8), Vector3(0.55, 0.45, 0.5), Vector3(0, PI / 2, s * 0.6)))
					n.tracks.append(func(age: float, _d: float) -> void:
						losa.position.y = piso_local - 0.3 + 0.42 * _sale(age, 0.15, 0.12 + 0.05 * k))
		18: # mazazo: bola con púas que se desploma y deja cráter
			var bola := _grupo(n, Vector3(0.15, 1.9, -r * 0.75))
			_metal(bola, VfxLib.mesh(&"ico"), HIERRO, _t(Vector3.ZERO, Vector3.ONE * 0.38))
			for k in 8:
				var v := Vector3(cos(TAU * k / 8.0), sin(TAU * k / 8.0) * 0.8, sin(TAU * k / 4.0 + 0.6) * 0.7).normalized()
				_metal(bola, _pica(), ACERO, Transform3D(VfxElements.aim(v) * Basis.from_scale(Vector3(1.6, 0.6, 1.6)), v * 0.18))
			_solido(bola, _cubo(), MADERA, _t(Vector3(0.1, 0.8, 0.2), Vector3(0.05, 0.55, 0.05), Vector3(0.25, 0, -0.15)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var k := clampf((age - 0.05) / 0.16, 0.0, 1.0)
				bola.position.y = lerpf(1.9, piso_local + 0.3, k * k)
				bola.visible = age < 0.55)
			for k in 10:
				var a := TAU * k / 10.0
				var borde := _solido(n, _roca(), PIEDRA, _t(Vector3(cos(a) * 0.7, piso_local - 0.3, -r * 0.75 + sin(a) * 0.7), Vector3(0.2, 0.14, 0.2), Vector3(k, k * 2.0, 0)))
				n.tracks.append(func(age: float, _d: float) -> void:
					borde.position.y = piso_local - 0.3 + 0.38 * _sale(age, 0.12, 0.2))
			_polvo(n, Vector3(0, piso_local, -r * 0.75), 0.6, 18, 3.5, 0.6, 0.45)
		20: # hoz a ras de tobillos con faldón de polvo
			_tajo(n, n, _arco(210, 0.18), _t(Vector3(0, piso_local + 0.22, 0), Vector3.ONE * r), 0.2)
			for k in 7:
				var a := deg_to_rad(-90.0 + 30.0 * k)
				_polvo(n, Vector3(sin(-a) * r * 0.9, piso_local, -cos(a) * r * 0.9), 0.15, 4, 1.4, 0.3, 0.28)
		23: # quebrantahuesos: dos mazas que se cierran de los costados
			for s: float in [-1.0, 1.0]:
				var maza := _grupo(n, Vector3(s * 1.6, 0.0, -r * 0.7))
				_metal(maza, _cubo(), HIERRO, _t(Vector3.ZERO, Vector3(0.18, 0.26, 0.24)))
				_solido(maza, _cubo(), MADERA, _t(Vector3(s * 0.55, 0, 0), Vector3(0.45, 0.05, 0.05)))
				for k in 3:
					_metal(maza, _pica(), HUESO, _t(Vector3(-s * 0.15, 0.17 * (k - 1), 0), Vector3(2.0, 0.22, 2.0), Vector3(0, 0, s * PI / 2)))
				n.tracks.append(func(age: float, _d: float) -> void:
					var k := clampf((age - 0.04) / 0.12, 0.0, 1.0)
					maza.position.x = s * (lerpf(1.6, 0.3, k * k) + 0.5 * _sale(age, 0.3, 0.26))
					maza.visible = age < 0.6)
			_cascotes(n, Vector3(0, 0, -r * 0.7), 8, 0.6, 0.6, 0.06, HUESO, _cubo(), 23, 0.16)
		25: # corte del campeón: aspa dorada en dos tiempos y destello vertical
			for k in 2:
				_tajo(n, n, _arco(130, 0.3), _t(Vector3.ZERO, Vector3(r if k else -r, r, r), Vector3(0, 0, 0.75)), 0.12, Color(1.0, 0.78, 0.3), 0.14 * k, 0.9)
			var luz := _metal(n, _estrella(2), Color(1.0, 0.85, 0.4), _t(Vector3(0, 0.1, -r), Vector3(0.02, 0.02, 0.02), Vector3(0, 0, PI / 2)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var k := sin(PI * clampf((age - 0.26) / 0.3, 0.0, 1.0))
				luz.scale = Vector3(1.3 * k + 0.001, 0.25 * k + 0.001, 1.0))
		28: # juicio del titán: mandoble colosal cae de punta y queda clavado
			var espada := _grupo(n, Vector3(0, 7.0, -r))
			_metal(espada, _hoja(0.11), ACERO, _t(Vector3(0, 2.6, 0), Vector3.ONE * 2.6, Vector3(PI, 0, 0)))
			_metal(espada, _cubo(), BRONCE, _t(Vector3(0, 2.32, 0), Vector3(0.6, 0.09, 0.12)))
			_solido(espada, _cubo(), MADERA, _t(Vector3(0, 2.75, 0), Vector3(0.09, 0.36, 0.09)))
			n.life = 2.2
			n.fade_time = 0.5
			n.tracks.append(func(age: float, _d: float) -> void:
				var k := clampf((age - 0.04) / 0.18, 0.0, 1.0)
				espada.position.y = lerpf(7.0, piso_local - 0.35, k * k))
			_grieta(n, n, _rajas(28, 7, TAU, 0.05), _t(Vector3(0, piso_local, -r), Vector3.ONE * 2.2), 0.25, 0.22, Color(1.0, 0.9, 0.65))
			_cascotes(n, Vector3(0, piso_local, -r), 12, 1.0, 1.0, 0.11, PIEDRA, null, 28, 0.22)
			_polvo(n, Vector3(0, piso_local, -r), 0.5, 22, 5.0, 0.5, 0.6)
			VfxLib.shake(0.35, 0.3)
	return n

# =============================== impacto sobre cada víctima ===============================

static func impacto(i: int, spec: SpellSpec, pos: Vector3, normal: Vector3) -> VfxNode:
	var n := _golpe(spec, pos, 0.75, -normal if absf(normal.y) < 0.9 else Vector3.FORWARD)
	var suelo := Firma.piso(pos).y - pos.y + 0.03
	match i:
		0:
			_tajo(n, n, _arco(60, 0.09), _t(Vector3(0, 0, 0.55), Vector3.ONE * 0.75, Vector3(0, 0, 0.6)), 0.08, SANGRE.lightened(0.3))
			_chispas(n, Vector3.ZERO, 0.5)
			_cascotes(n, Vector3.ZERO, 6, 0.3, 0.3, 0.022, SANGRE, VfxLib.mesh(&"ico"), 1)
		3: # el yelmo se parte en dos
			for s: float in [-1.0, 1.0]:
				var mitad := _grupo(n, Vector3(s * 0.04, 0.35, 0))
				_metal(mitad, _placa("yelmo", PackedVector2Array([Vector2(0, -0.14), Vector2(0.2, -0.14), Vector2(0.18, 0.1), Vector2(0.09, 0.2), Vector2(0, 0.22)]), 0.16), HIERRO, _t(Vector3.ZERO, Vector3(s, 1, 1)))
				n.tracks.append(func(age: float, _d: float) -> void:
					mitad.position = Vector3(s * (0.04 + age * 1.6), 0.35 + age * 2.2 - 6.0 * age * age, 0)
					mitad.rotation.z = -s * age * 7.0)
			_chispas(n, Vector3(0, 0.35, 0), 1.0)
		5:
			_polvo(n, Vector3.ZERO, 0.1, 8, 2.5, 0.0, 0.3, true, Color(0.7, 0.68, 0.64))
			_tajo(n, n, _arco(100, 0.2), _t(Vector3(0, 0, -0.35), Vector3.ONE * 0.6, Vector3(PI / 2, 0, PI)), 0.1)
		8: # estrella de porrazo y esquirlas girando sobre la cabeza
			var e := _metal(n, _estrella(6), BRONCE.lightened(0.4), _t(Vector3(0, 0, 0.25), Vector3.ONE * 0.05))
			n.tracks.append(func(age: float, _d: float) -> void:
				e.scale = Vector3.ONE * maxf(0.001, sin(PI * clampf(age / 0.3, 0.0, 1.0)) * 0.55))
			var ronda := _grupo(n, Vector3(0, 0.6, 0))
			for k in 3:
				_metal(ronda, _estrella(4), ACERO, _t(Vector3(cos(TAU * k / 3.0), 0, sin(TAU * k / 3.0)) * 0.3, Vector3.ONE * 0.09))
			VfxElements.spin(n, ronda, Vector3.UP, 9.0)
		10:
			for k in 3:
				_tajo(n, n, _arco(50, 0.1, 0.1), _t(Vector3(0.12 * (k - 1), 0, 0.5), Vector3.ONE * 0.6, Vector3(0, 0, -0.95)), 0.1, SANGRE.lightened(0.15), 0.03 * k)
			_cascotes(n, Vector3.ZERO, 10, 0.25, 0.15, 0.025, SANGRE, VfxLib.mesh(&"ico"), 10)
		13:
			_tajo(n, n, _arco(80, 0.07), _t(Vector3(0, 0, 0.8), Vector3.ONE, Vector3.ZERO), 0.07, Color.WHITE)
			_cascotes(n, Vector3.ZERO, 5, 0.15, 0.5, 0.03, SANGRE, VfxLib.mesh(&"ico"), 13)
		15:
			for s: float in [-1.0, 1.0]:
				var cuna := _metal(n, _hoja(0.2), ACERO, _t(Vector3.ZERO, Vector3.ONE * 0.4, Vector3(0, 0, -s * PI / 2)))
				n.tracks.append(func(age: float, _d: float) -> void:
					cuna.position.x = s * _sale(age, 0.25) * 0.55)
			_chispas(n, Vector3.ZERO, 0.6, 0.05, Vector3.UP, 30.0)
		18:
			_chispas(n, Vector3.ZERO, 1.2, 0.07)
			_cascotes(n, Vector3(0, suelo, 0), 7, 0.5, 0.9, 0.09, PIEDRA, null, 18)
		20:
			_polvo(n, Vector3(0, suelo, 0), 0.3, 12, 2.0, 0.2, 0.35)
			_aro(n, n, Vector3(0, suelo + 0.1, 0), 0.15, 0.7, 0.25, ACERO, 0.0, 0.1)
		23:
			_cascotes(n, Vector3.ZERO, 14, 0.5, 0.45, 0.05, HUESO, _hoja(0.2), 231)
		25:
			for k in 2:
				_tajo(n, n, _arco(50, 0.14), _t(Vector3(0, 0, 0.6), Vector3.ONE * 0.8, Vector3(0, 0, 0.75 if k else -0.75)), 0.07, Color(1.0, 0.8, 0.35), 0.08 * k)
		28:
			_aro(n, n, Vector3(0, 0, 0), 0.2, 1.3, 0.3, Color(1.0, 0.92, 0.7), 0.0, 0.05, 0.0, Vector3(PI / 2, 0, 0))
			_chispas(n, Vector3.ZERO, 1.4, 0.08)
		_:
			# Las técnicas de área no dibujan nada sobre cada víctima más que las chispas del acero.
			_chispas(n, Vector3.ZERO, 0.5)
	return n

# =============================== áreas de un golpe ===============================

static func pulso(_i: int, spec: SpellSpec, pos: Vector3, _radio: float) -> VfxNode:
	return Firma.nada(spec, pos) # en el Guerrero todo el cuerpo va en el estallido

static func estallido(i: int, spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	var suelo := Firma.piso(pos, 2.5, 0.0)
	var n := _golpe(spec, suelo + Vector3.UP * 0.03, 1.6, _frente())
	_maestria(n, spec, Vector3.ZERO, radio * 0.5)
	VfxLib.shake(0.25, 0.25)
	match i:
		1: # pisotón: el piso se hunde y se raja en rayos irregulares; saltan losas
			Firma.pieza(n, _disco(9), _mat("grieta"), _t(Vector3.ZERO, Vector3.ONE * radio * 0.55, Vector3(-PI / 2, 0, 0)), {&"tinte": TIERRA, &"avance": 1.0})
			_grieta(n, n, _rajas(1, 9, TAU, 0.045), _t(Vector3(0, 0.01, 0), Vector3.ONE * radio), 0.18)
			for k in 9:
				var a := TAU * k / 9.0 + 0.3 * sin(k * 7.0)
				var d := radio * (0.3 + 0.3 * absf(sin(k * 3.0)))
				var losa := _solido(n, _losa(), TIERRA.lerp(PIEDRA, 0.4), _t(Vector3(cos(a) * d, -0.2, sin(a) * d), Vector3.ONE * (0.35 + 0.09 * radio)))
				losa.basis = Basis(Vector3(-sin(a), 0, cos(a)), 0.9) * Basis(Vector3.RIGHT, -PI / 2) * losa.basis
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := maxf(0.0, age - 0.05)
					losa.position.y = -0.2 + maxf(0.0, 4.2 * t - 9.0 * t * t) + 0.22 * _sale(t, 0.1))
			_polvo(n, Vector3(0, 0.15, 0), radio * 0.5, 30, radio * 2.2, 0.15, 0.55)
		6: # arremetida: rejas de tierra que empujan hacia afuera dejando surcos
			for k in 8:
				var a := TAU * k / 8.0
				var fuera := Vector3(cos(a), 0, sin(a))
				var reja := _grupo(n)
				reja.rotation.y = -a + PI / 2
				for s: float in [-1.0, 1.0]:
					_solido(reja, _losa(), TIERRA, _t(Vector3(s * 0.2, 0.22, 0), Vector3(0.5, 0.55, 0.6), Vector3(-0.35, s * 0.7, 0)))
				_grieta(n, n, _rajas(6, 1, 0.1, 0.06), Transform3D(Basis(Vector3.UP, -a - PI / 2) * Basis.from_scale(Vector3(radio, 1, radio)), Vector3.ZERO), 0.3)
				n.tracks.append(func(age: float, _d: float) -> void:
					reja.position = fuera * radio * _sale(age, 0.3)
					reja.visible = age < 1.1)
			_polvo(n, Vector3(0, 0.2, 0), radio * 0.8, 26, radio * 1.5, 0.3, 0.6)
		11: # martillo sísmico: una falla que corre hacia adelante, con las losas levantándose en fila
			_grieta(n, n, _rajas(11, 1, 0.1, 0.075), _t(Vector3(0, 0.01, 0), Vector3(radio, 1, radio)), 0.4)
			_grieta(n, n, _rajas(111, 3, 0.9, 0.035), _t(Vector3(0, 0.01, 0), Vector3.ONE * radio * 0.7), 0.35, 0.05)
			var pasos := 7
			for k in pasos:
				var z := -radio * (k + 0.6) / pasos
				for s: float in [-1.0, 1.0]:
					var losa := _solido(n, _losa(), PIEDRA, _t(Vector3(s * 0.38, -0.7, z), Vector3(0.75, 0.8, 0.8) * (0.7 + 0.09 * k), Vector3(0.2, PI / 2 + s * 0.2, -s * 0.55)))
					n.tracks.append(func(age: float, _d: float) -> void:
						losa.position.y = -0.7 + 0.95 * _sale(age, 0.1, 0.055 * k))
				_cascotes(n, Vector3(0, 0, z), 3, 0.25, 0.7, 0.09, TIERRA, null, 110 + k, 0.055 * k)
				_polvo(n, Vector3(0, 0.1, z), 0.3, 4, 1.8, 0.8, 0.4)
			_polvo(n, Vector3(0, 0.1, 0), radio, 24, 0.8, 0.1, 0.35) # borde del área real
		16: # rugido: anillos de aire dentados que salen de la boca
			var alto := 1.45
			for k in 4:
				_aro(n, n, Vector3(0, alto - 0.3 * k, 0), 0.4, radio * (1.0 - 0.07 * k), 0.45, Color(0.82, 0.8, 0.76), 0.09 * k, 0.1, 0.07)
			_polvo(n, Vector3(0, 0.1, 0), radio * 0.3, 24, radio * 2.4, 0.0, 0.4, true, Color(0.55, 0.5, 0.42))
		21: # grito de asedio: estandartes que se clavan alrededor
			for k in 6:
				var a := TAU * (k + 0.5) / 6.0
				var est := _grupo(n, Vector3(cos(a), 0, sin(a)) * radio * 0.85)
				est.rotation.y = -a + PI / 2
				_solido(est, _pica(), MADERA, _t(Vector3.ZERO, Vector3(1.4, 2.4, 1.4)))
				var pano := _grupo(est, Vector3(0, 1.75, 0))
				_solido(pano, _placa("pendon", PackedVector2Array([Vector2(0, 0.22), Vector2(0.75, 0.16), Vector2(0.5, -0.02), Vector2(0.72, -0.3), Vector2(0, -0.24)]), 0.012), TELA, Transform3D.IDENTITY)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf((age - 0.04 * k) / 0.16, 0.0, 1.0)
					est.position.y = lerpf(2.5, 0.0, t * t)
					est.visible = age > 0.04 * k
					pano.rotation.y = sin(age * 13.0 + k) * 0.4)
			for k in 2:
				_aro(n, n, Vector3(0, 0.12, 0), 0.5, radio, 0.5, TELA.lightened(0.2), 0.2 * k, 0.06, 0.12)
		26: # choque de escudos: dos hojas que se cierran de golpe y aros de metal
			for s: float in [-1.0, 1.0]:
				var esc := _grupo(n, Vector3(s * 1.8, 1.1, -1.4))
				_metal(esc, _torre(), HIERRO, _t(Vector3(0, -0.6, 0), Vector3.ONE * 0.8, Vector3(0, -s * 0.35, 0)))
				_metal(esc, _disco(10), BRONCE, _t(Vector3(0, 0, 0.1), Vector3.ONE * 0.3))
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf(age / 0.1, 0.0, 1.0)
					esc.position.x = s * (lerpf(1.8, 0.34, t * t) + 0.7 * _sale(age, 0.4, 0.22))
					esc.visible = age < 0.8)
			_chispas(n, Vector3(0, 1.1, -1.4), 1.6, 0.07)
			for k in 3:
				_aro(n, n, Vector3(0, 0.25, 0), 0.3, radio, 0.3, ACERO, 0.1 + 0.08 * k, 0.025)
		_:
			_polvo(n, Vector3(0, 0.1, 0), radio * 0.5, 20, radio, 0.2, 0.5)
	return n

# =============================== zonas que siguen al guerrero ===============================

static func zona(i: int, spec: SpellSpec) -> VfxNode:
	var n := Firma.nodo(spec)
	var R := maxf(spec.radius, 0.5)
	var rueda := _grupo(n)
	match i:
		4: # torbellino: dos cintas de acero y polvo que sube
			for k in 2:
				var g := _grupo(rueda, Vector3(0, 0.75 + 0.45 * k, 0))
				g.rotation = Vector3(0.12 - 0.24 * k, PI * k, 0.1)
				Firma.pieza(g, _arco(230, 0.2), _mat("acero"), _t(Vector3.ZERO, Vector3.ONE * R * (0.92 - 0.2 * k)), {&"tinte": ACERO, &"avance": 1.0, &"cola": 1.0})
			VfxElements.spin(n, rueda, Vector3.UP, -14.0)
			_polvo(n, Vector3(0, 0.1, 0), R * 0.7, 24, 0.6, 2.2, 0.45, false)
		9: # círculo de acero: ocho hojas sueltas en órbita, puntas afuera
			for k in 8:
				var a := TAU * k / 8.0
				var v := Vector3(cos(a), 0, sin(a))
				_metal(rueda, _hoja(0.09), ACERO, Transform3D(VfxElements.aim(v, PI / 2) * Basis.from_scale(Vector3.ONE * 0.85), v * (R - 0.85) + Vector3.UP * 0.95))
			VfxElements.spin(n, rueda, Vector3.UP, 5.5)
			_grieta(n, n, _rajas(9, 24, TAU, 0.012), _t(Vector3(0, 0.03, 0), Vector3.ONE * R), 0.4)
		14: # bastión de picas: estacas inclinadas en el borde que salen y entran
			var picas: Array[Node3D] = []
			for k in 14:
				var a := TAU * k / 14.0
				var v := Vector3(cos(a), 0, sin(a))
				var p := _grupo(rueda, v * R * 0.8)
				_solido(p, _pica(), MADERA, Transform3D(VfxElements.aim(v + Vector3.UP * 1.1) * Basis.from_scale(Vector3(2.2, 1.5, 2.2)), Vector3.ZERO))
				_metal(p, _pica(), ACERO, Transform3D(VfxElements.aim(v + Vector3.UP * 1.1) * Basis.from_scale(Vector3(2.6, 0.4, 2.6)), (v + Vector3.UP * 1.1).normalized() * 1.2))
				picas.append(p)
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in picas.size():
					picas[k].position.y = -0.9 + 0.9 * _sale(age, 0.18, 0.02 * k) - 0.18 * maxf(0.0, sin(age * 9.0 + PI * (k % 2))))
		19: # foso de lanzas: pozo oscuro y lanzas verticales que pinchan en oleadas
			Firma.pieza(n, _disco(12), _mat("grieta"), _t(Vector3(0, 0.02, 0), Vector3.ONE * R * 2.0, Vector3(-PI / 2, 0, 0)), {&"tinte": TIERRA, &"avance": 1.0})
			var lanzas: Array[Node3D] = []
			for k in 22:
				var d := R * sqrt((k + 1.5) / 24.0)
				var a := k * 2.4
				lanzas.append(_solido(n, _pica(), MADERA.lightened(0.15), _t(Vector3(cos(a) * d, -1.2, sin(a) * d), Vector3(1.6, 1.1, 1.6))))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in lanzas.size():
					var onda := maxf(0.0, sin(age * 7.0 - lanzas[k].position.length() * 2.2))
					lanzas[k].position.y = -1.15 + 1.1 * onda)
		24: # muralla de filos: cuchillas altas paradas que giran a golpes y respiran
			for k in 10:
				var a := TAU * k / 10.0
				var cuchilla := _grupo(rueda, Vector3(cos(a), 0, sin(a)) * R * 0.92)
				cuchilla.rotation.y = -a
				_metal(cuchilla, _placa("cuchilla", PackedVector2Array([Vector2(-0.16, 0), Vector2(0.14, 0), Vector2(0.3, 1.2), Vector2(0.05, 1.65), Vector2(-0.16, 1.35)]), 0.05), ACERO, Transform3D.IDENTITY)
			n.tracks.append(func(age: float, _d: float) -> void:
				var paso := floorf(age / 0.22)
				rueda.rotation.y = (paso + smoothstep(0.0, 0.45, age / 0.22 - paso)) * TAU / 20.0
				rueda.scale = Vector3(1, _sale(age, 0.2), 1) * Vector3(1.0 + 0.08 * sin(age * 14.0), 1, 1.0 + 0.08 * sin(age * 14.0)))
			_polvo(n, Vector3(0, 0.05, 0), R * 0.9, 14, 0.5, 0.2, 0.3, false)
		29: # avalancha: peñascos rodando a los tumbos
			var penascos: Array[MeshInstance3D] = []
			for k in 9:
				penascos.append(_solido(rueda, _roca(), PIEDRA.darkened(0.15 * (k % 3)), _t(Vector3.ZERO, Vector3.ONE * (0.22 + 0.09 * (k % 3)))))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in penascos.size():
					var p := penascos[k]
					var a := TAU * k / 9.0 + age * (3.4 + 0.4 * (k % 3))
					var d := R * (0.55 + 0.19 * (k % 3))
					var lado := 0.22 + 0.09 * (k % 3)
					p.basis = Basis(Vector3(cos(a), 0, sin(a)), age * 9.0 + k) * Basis.from_scale(Vector3.ONE * lado)
					p.position = Vector3(cos(a) * d, lado + absf(sin(age * 7.0 + k * 1.7)) * 0.55, sin(a) * d))
			_polvo(n, Vector3(0, 0.15, 0), R * 0.75, 36, 0.9, 0.9, 0.6, false)
		_:
			_polvo(n, Vector3(0, 0.1, 0), R, 16, 0.5, 0.5, 0.4, false)
	_maestria(n, spec, Vector3(0, 0.05, 0), R * 0.5)
	return n

# =============================== guardias ===============================

## Delante de los ojos del que lo lleva: en primera persona sigue hacia dónde mira.
static func _al_frente(n: VfxNode, holder: Node3D) -> void:
	n.tracks.append(func(_age: float, _d: float) -> void:
		if not n.is_inside_tree():
			return
		var cam := n.get_viewport().get_camera_3d()
		if cam and cam.global_position.distance_to(n.global_position) < 2.0:
			holder.global_basis = Firma.rumbo(-cam.global_basis.z))

static func escudo(i: int, spec: SpellSpec) -> VfxNode:
	var n := Firma.nodo(spec)
	var frente := _grupo(n)
	var cuerpo := _grupo(frente)
	_al_frente(n, frente)
	var piezas: Array[Node3D] = [] # para romperlas y para leer la capacidad
	match i:
		2: # guardia alta: cometa alzada sobre la cabeza
			var alta := _grupo(cuerpo, Vector3(0, 1.12, -0.95))
			alta.rotation.x = 1.05
			_metal(alta, _cometa(), HIERRO, _t(Vector3.ZERO, Vector3.ONE * 0.9))
			_metal(alta, _cubo(), BRONCE, _t(Vector3(0, 0, 0.09), Vector3(0.045, 0.5, 0.02)))
			_metal(alta, _cubo(), BRONCE, _t(Vector3(0, 0.2, 0.09), Vector3(0.32, 0.045, 0.02)))
			piezas.append(alta)
			n.tracks.append(func(age: float, _d: float) -> void:
				alta.position.y = lerpf(0.2, 1.12, _sale(age, 0.14)))
		7: # muralla de hierro: tres planchas de torre que brotan del piso
			for k in 3:
				var a := 0.62 * (k - 1)
				var plancha := _grupo(cuerpo, Vector3(sin(a), 0, -cos(a)) * 1.55)
				plancha.rotation.y = -a
				_metal(plancha, _torre(), HIERRO, _t(Vector3.ZERO, Vector3(0.95, 0.85, 1)))
				for j in 6:
					_metal(plancha, VfxLib.mesh(&"ico"), BRONCE, _t(Vector3(0.3 if j % 2 else -0.3, 0.2 + 0.4 * (j / 2), 0.1), Vector3.ONE * 0.04))
				piezas.append(plancha)
				n.tracks.append(func(age: float, _d: float) -> void:
					plancha.position.y = -1.0 - 1.4 * (1.0 - _sale(age, 0.16, 0.05 * k)))
			_polvo(n, Vector3(0, -0.95, 0), 1.5, 18, 1.5, 0.4, 0.4)
		12: # escudo remachado: rodela que gira y se traba
			var rodela := _grupo(cuerpo, Vector3(0, -0.05, -1.05))
			_solido(rodela, _disco(14), MADERA, _t(Vector3.ZERO, Vector3.ONE * 0.86))
			_metal(rodela, VfxLib.mesh(&"ico"), BRONCE, _t(Vector3(0, 0, 0.06), Vector3(0.11, 0.11, 0.08)))
			for k in 12:
				var v := Vector3(cos(TAU * k / 12.0), sin(TAU * k / 12.0), 0)
				_metal(rodela, _cubo(), HIERRO, _t(v * 0.41, Vector3(0.12, 0.03, 0.03), Vector3(0, 0, TAU * k / 12.0 + PI / 2)))
				_metal(rodela, VfxLib.mesh(&"ico"), ACERO, _t(v * 0.33 + Vector3(0, 0, 0.07), Vector3.ONE * 0.028))
			piezas.append(rodela)
			n.tracks.append(func(age: float, _d: float) -> void:
				var k := _sale(age, 0.3)
				rodela.rotation.z = TAU * (1.0 - k)
				rodela.scale = Vector3.ONE * lerpf(0.4, 1.0, k))
		17: # coraza de roca: lajas que suben del piso y se ensamblan
			for k in 10:
				var a := 0.5 * (k % 5 - 2)
				var fin := Vector3(sin(a) * 1.15, -0.55 + 0.42 * (k / 5) + 0.05 * (k % 2), -cos(a) * 1.15)
				var laja := _solido(cuerpo, _losa(), PIEDRA.darkened(0.1 * (k % 3)), _t(fin, Vector3(0.48, 0.45, 0.5), Vector3(0, -a, 0.6 * sin(k * 2.0))))
				piezas.append(laja)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := _sale(age, 0.3, 0.025 * k)
					laja.position = Vector3(fin.x * (1.6 - 0.6 * t), lerpf(-1.2, fin.y, t), fin.z * (1.6 - 0.6 * t)))
			_polvo(n, Vector3(0, -0.9, 0), 1.2, 16, 0.8, 1.2, 0.35)
		22: # guardia del gigante: un solo escudo enorme que emerge lento
			var gigante := _grupo(cuerpo, Vector3(0, -3.2, -1.9))
			_solido(gigante, _cometa(), PIEDRA, _t(Vector3(0, 1.3, 0), Vector3(2.1, 1.6, 2.0)))
			_metal(gigante, _cubo(), HIERRO, _t(Vector3(0, 1.75, 0.22), Vector3(1.0, 0.07, 0.04)))
			_metal(gigante, _cubo(), HIERRO, _t(Vector3(0, 1.0, 0.22), Vector3(0.09, 1.0, 0.04)))
			piezas.append(gigante)
			n.tracks.append(func(age: float, _d: float) -> void:
				gigante.position.y = lerpf(-3.2, -1.55, smoothstep(0.0, 0.55, age))
				gigante.position.x = sin(age * 55.0) * 0.03 * maxf(0.0, 1.0 - age / 0.6))
			_polvo(n, Vector3(0, -0.95, -1.9), 1.0, 26, 2.5, 0.5, 0.55)
			_grieta(n, frente, _rajas(22, 5, 2.6, 0.035), _t(Vector3(0, -0.96, -1.9), Vector3.ONE * 1.8), 0.5)
		27: # última defensa: ronda de escudos gastados clavados alrededor
			for k in 8:
				var a := TAU * k / 8.0
				var p := _grupo(n, Vector3(sin(a), 0, -cos(a)) * 1.45)
				p.rotation = Vector3(0.0, -a, 0.14 * sin(k * 5.0))
				_solido(p, _cometa() if k % 2 else _disco(9), MADERA, _t(Vector3(0, -0.5, 0), Vector3.ONE * (0.6 if k % 2 else 0.75)))
				_metal(p, VfxLib.mesh(&"ico"), HIERRO, _t(Vector3(0, -0.5, 0.08), Vector3.ONE * 0.09))
				piezas.append(p)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf((age - 0.035 * k) / 0.14, 0.0, 1.0)
					p.position.y = lerpf(1.8, 0.0, t * t))
			_polvo(n, Vector3(0, -0.95, 0), 1.45, 22, 0.7, 0.3, 0.3)
	_maestria(n, spec, Vector3(0, -0.9, -0.8), 0.7)
	var total := piezas.size()
	n.set_meta(&"fuerza", func(ratio: float) -> void:
		var quedan := maxi(1, ceili(total * ratio))
		for k in total:
			piezas[k].visible = k < quedan)
	return n

static func golpe_escudo(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	var n := _golpe(spec, pos, 0.6, _frente())
	_chispas(n, Vector3.ZERO, 0.9, 0.05)
	match i:
		2: _aro(n, n, Vector3.ZERO, 0.05, 0.6, 0.2, BRONCE, 0.0, 0.08, 0.0, Vector3(PI / 2, 0, 0))
		7: _aro(n, n, Vector3.ZERO, 0.3, 0.9, 0.25, HIERRO, 0.0, 0.25, 0.0, Vector3(PI / 2, 0, 0))
		12:
			var e := _metal(n, _estrella(12), ACERO, _t(Vector3.ZERO, Vector3.ONE * 0.05))
			n.tracks.append(func(age: float, _d: float) -> void:
				e.scale = Vector3.ONE * maxf(0.001, sin(PI * clampf(age / 0.2, 0.0, 1.0)) * 0.4))
		17: _cascotes(n, Vector3.ZERO, 8, 0.4, 0.2, 0.05, PIEDRA, null, 170)
		22: _polvo(n, Vector3.ZERO, 0.3, 12, 1.5, -0.8, 0.35)
		27: _cascotes(n, Vector3.ZERO, 7, 0.4, 0.4, 0.06, MADERA, _hoja(0.18), 270)
	return n

static func rotura(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	var suelo := Firma.piso(pos)
	var n := _golpe(spec, pos, 1.3, _frente())
	var bajo := suelo.y - pos.y + 0.05
	match i:
		2, 12:
			for s: float in [-1.0, 1.0]:
				var mitad := _grupo(n, Vector3(s * 0.15, 0.2, -0.9))
				_metal(mitad, _cometa() if i == 2 else _disco(14), HIERRO, _t(Vector3.ZERO, Vector3(0.45, 0.9, 1)))
				n.tracks.append(func(age: float, _d: float) -> void:
					mitad.position.x = s * (0.15 + age * 0.8)
					mitad.position.y = maxf(bajo, 0.2 - 4.0 * age * age)
					mitad.rotation.z = -s * minf(age * 3.0, 1.5))
		7: _cascotes(n, Vector3(0, 0, -1.3), 9, 0.8, 0.5, 0.22, HIERRO, _losa(), 70)
		17: _cascotes(n, Vector3(0, 0, -1.0), 16, 0.9, 0.6, 0.12, PIEDRA, null, 171)
		22:
			_cascotes(n, Vector3(0, bajo, -1.9), 12, 0.9, 1.1, 0.3, PIEDRA, null, 220)
			_polvo(n, Vector3(0, bajo, -1.9), 0.8, 24, 3.0, 0.4, 0.6)
		27: _cascotes(n, Vector3.ZERO, 18, 1.6, 0.6, 0.11, MADERA, _hoja(0.2), 271)
	_chispas(n, Vector3.ZERO, 1.2, 0.07)
	return n

# =============================== carga ===============================

## Cada técnica tensa el arma a su manera. [tipo, cantidad, ritmo, color]
const CARGAS := [
	["brillo", 1, 1.6, ACERO], ["guijarros", 8, 1.0, TIERRA], ["remaches", 4, 1.0, BRONCE], ["muescas", 3, 1.0, HIERRO],
	["aro", 1, 2.4, ACERO], ["brillo", 2, -2.6, ACERO], ["guijarros", 12, -2.2, PIEDRA], ["remaches", 6, -1.0, HIERRO],
	["latido", 1, 3.0, BRONCE], ["orbita", 4, 4.0, ACERO], ["gotas", 6, 0.8, SANGRE], ["guijarros", 14, 4.5, PIEDRA],
	["remaches", 10, 2.0, BRONCE], ["aro", 3, -1.2, HIERRO], ["astillas", 5, 1.0, MADERA], ["muescas", 6, -1.0, ACERO],
	["aro", 2, 5.0, HUESO], ["orbita", 6, -1.5, PIEDRA], ["latido", 3, 1.2, HIERRO], ["astillas", 9, -2.0, MADERA],
	["arrastre", 1, 1.0, TIERRA], ["jirones", 4, 1.0, TELA], ["polvo", 14, 0.4, PIEDRA], ["muescas", 2, 3.0, HUESO],
	["orbita", 9, 2.2, ACERO], ["brillo", 3, 0.9, Color(1.0, 0.8, 0.35)], ["latido", 2, 5.0, ACERO], ["polvo", 8, -0.6, MADERA],
	["aro", 4, 0.7, Color(1.0, 0.92, 0.7)], ["arrastre", 3, -1.0, PIEDRA]]

static func carga(i: int, spec: SpellSpec, ancla: Node3D) -> VfxNode:
	var n := Firma.nodo(spec, 0.12)
	var c: Array = CARGAS[i]
	var tipo: String = c[0]
	var cuantos: int = c[1]
	var ritmo: float = c[2]
	var color: Color = c[3]
	var L := maxf(float(ancla.get_meta(&"largo", 0.7)), 0.25)
	var en_pie := is_zero_approx(float(ancla.get_meta(&"largo", 0.7)))
	var e := 4.0 if en_pie else 1.0 # en el piso, adelante, tiene que leerse desde lejos
	var g := _grupo(n)
	var partes: Array[MeshInstance3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = i + 1
	for k in cuantos:
		match tipo:
			"brillo": partes.append(Firma.pieza(g, _estrella(4), _mat("acero"), _t(Vector3.ZERO, Vector3.ONE * 0.05), {&"tinte": color, &"avance": 1.0, &"cola": 2.0}))
			"guijarros", "polvo": partes.append(_solido(g, _roca(), color, _t(Vector3.ZERO, Vector3.ONE * 0.011 * e * rng.randf_range(0.7, 1.5))))
			"remaches": partes.append(_metal(g, VfxLib.mesh(&"ico"), color, _t(Vector3.ZERO, Vector3.ONE * 0.012 * e)))
			"muescas": partes.append(_metal(g, _hoja(0.3), color, _t(Vector3.ZERO, Vector3(0.05, 0.07, 0.05) * e)))
			"aro", "latido": partes.append(Firma.pieza(g, _arco(360, 0.12, 0.1 if tipo == "latido" else 0.0), _mat("acero"), Transform3D.IDENTITY, {&"tinte": color, &"avance": 1.0, &"cola": 2.0}))
			"orbita": partes.append(_metal(g, _hoja(0.16), color, _t(Vector3.ZERO, Vector3.ONE * 0.07 * e)))
			"gotas": partes.append(_solido(g, VfxLib.mesh(&"ico"), color, _t(Vector3.ZERO, Vector3(0.008, 0.016, 0.008) * e)))
			"astillas": partes.append(_solido(g, _pica(), color, _t(Vector3.ZERO, Vector3(0.14, 0.09, 0.14) * e)))
			"arrastre": partes.append(Firma.pieza(g, _rajas(i, 3, 1.2, 0.09), _mat("grieta"), Transform3D.IDENTITY, {&"tinte": color, &"avance": 0.0}))
			"jirones": partes.append(_solido(g, _placa("jiron", PackedVector2Array([Vector2(0, 0.3), Vector2(1.0, 0.1), Vector2(0.6, 0), Vector2(0.9, -0.3), Vector2(0, -0.2)]), 0.02), color, _t(Vector3.ZERO, Vector3.ONE * 0.09 * e)))
	if tipo in ["polvo", "arrastre", "guijarros"]:
		_polvo(n, Vector3.ZERO, 0.03 * e, cuantos, 0.15 * e, 0.25 * signf(ritmo), 0.035 * e, false, color.lightened(0.2))
	n.tracks.append(func(age: float, _d: float) -> void:
		var q := Firma.carga_de(n)
		var fuerza := 0.45 + 0.55 * maxf(q, clampf(age / 0.7, 0.0, 1.0))
		var t := age * ritmo
		var tiembla := Vector3(sin(age * 47.0), sin(age * 61.0), 0) * 0.004 * fuerza * e
		for k in partes.size():
			var p := partes[k]
			var f := float(k) / partes.size()
			var a := TAU * f + t * 3.0
			var base := p.basis.orthonormalized()
			var escala := p.basis.get_scale()
			match tipo:
				"brillo":
					p.position = Vector3(0, L * (fposmod(t + f, 1.0) - 0.5), 0.02)
					p.scale = Vector3.ONE * 0.075 * fuerza * sin(PI * fposmod(t + f, 1.0)) + Vector3.ONE * 0.001
				"guijarros":
					p.position = Vector3(cos(a) * 0.09 * e, fposmod(t * 0.3 + f, 1.0) * 0.14 * e * fuerza - 0.05 * e, sin(a) * 0.09 * e) + tiembla
				"polvo":
					p.position = Vector3(cos(TAU * f) * 0.07, L * (f - 0.5), sin(TAU * f) * 0.07) * (1.0 + 0.4 * sin(t * 5.0 + k)) + tiembla
				"remaches":
					p.position = Vector3(0.035 * e * (1.0 if k % 2 else -1.0), L * (float(k / 2) / maxf(1.0, cuantos / 2) - 0.35), 0) * Vector3(1.0 + 1.6 * (1.0 - fuerza), 1, 1) + tiembla
				"muescas":
					p.visible = f <= fuerza
					p.position = Vector3(0.03 * e, L * (f - 0.3) , 0) + tiembla
					p.basis = Basis(Vector3.BACK, -PI / 2 * signf(ritmo)) * Basis.from_scale(escala)
				"aro", "latido":
					var w := fposmod(t * 0.6 + f, 1.0)
					var radio := (lerpf(0.13, 0.02, w) if tipo == "aro" else 0.04 + 0.05 * pow(absf(sin(t * PI + f * PI)), 6.0)) * e
					p.basis = Basis.from_scale(Vector3.ONE * radio)
					p.position = Vector3(0, L * (f - 0.4), 0)
					if tipo == "latido":
						p.basis = Basis(Vector3.RIGHT, PI / 2) * p.basis
				"orbita":
					p.position = Vector3(cos(a) * 0.07 * e, L * 0.4 * sin(a * 0.5), sin(a) * 0.07 * e)
					p.basis = Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -PI / 2) * Basis.from_scale(escala)
				"gotas":
					p.position = Vector3(0, L * (f - 0.4) - fposmod(t + f * 3.0, 1.0) * 0.12 * e, 0.015)
				"astillas":
					p.position = Vector3(cos(TAU * f), sin(TAU * f) * 0.6, 0) * lerpf(0.2, 0.05, fuerza) * e + tiembla
					p.basis = VfxElements.aim(-p.position) * Basis.from_scale(escala)
				"arrastre":
					p.basis = Basis(Vector3.UP, TAU * f) * Basis.from_scale(Vector3.ONE * 0.16 * e)
					p.position = Vector3(0, -L * 0.45, 0)
					p.set_instance_shader_parameter(&"avance", fposmod(t + f, 1.0))
				"jirones":
					p.position = Vector3(0, L * (f - 0.2), 0)
					p.basis = Basis(Vector3.UP, sin(t * 9.0 + k) * 0.7) * Basis(Vector3.BACK, sin(t * 7.0 + k) * 0.3) * Basis.from_scale(escala)
			if tipo in ["remaches", "gotas", "guijarros"]:
				p.basis = base * Basis.from_scale(escala))
	return n

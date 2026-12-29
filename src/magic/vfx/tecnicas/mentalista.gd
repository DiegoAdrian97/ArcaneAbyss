extends RefCounted
## Firmas del Mentalista: el aire se deforma. Lentes, anillos de refracción, cosas suspendidas, ecos de
## silueta y manchas simétricas. Sin llamas ni chispas.

const G := preload("res://src/magic/vfx/tecnicas/arcano.gd") ## solo los constructores de mallas

## [malla, movimiento, materia]
const HUELLAS := [
	["lente_doble_aro", "respira", "lente"], ["aros_bajo_la_victima", "suben", "lente"], ["siluetas_en_ronda", "rodean", "eco"],
	["casco_de_lentes", "encastra", "lente"], ["embudo_de_aros", "baja", "lente"], ["aguja_enhebrada", "enhebra", "eco"],
	["par_de_ojos", "miran", "eco"], ["ola_plana", "barre", "lente"], ["tres_espejos", "orbitan_reflejando", "eco"],
	["arcos_rotos", "orbita_quebrada", "lente"], ["flechas_invertidas", "corren_atras", "lente"], ["huecos", "se_borran", "mancha"],
	["arcos_boca", "tiemblan", "eco"], ["vendas", "envuelven", "mancha"], ["disco_horizonte", "traga_en_espiral", "mancha"],
	["fotos_sueltas", "dan_tumbos", "eco"], ["punta_de_flecha", "embiste", "lente"], ["lazos_cerebrales", "ramifica", "eco"],
	["cascaras_concentricas", "empujan_en_serie", "lente"], ["ojo_gigante", "se_abre", "mancha"], ["garfios_gemelos", "vacilan", "mancha"],
	["escuadra_y_flechas", "trepan", "lente"], ["vidrio_partido", "se_desencaja", "lente"], ["cubos_suspendidos", "quietos_en_red", "lente"],
	["marcos_cubicos", "se_encogen", "lente"], ["balanza", "se_inclina", "eco"], ["barrotes", "enjaulan", "eco"],
	["espirales", "giran_descentradas", "mancha"], ["dobles_invertidos", "giran_cabeza_abajo", "eco"], ["reja_del_cielo", "se_desploma", "lente"]]

## [mano, preparación pos, rot, remate pos, rot, giro del torso]
const GESTOS := [
	["r", Vector3(0.20, -0.08, -0.34), Vector3(10, 30, 60), Vector3(0.12, -0.16, -0.62), Vector3(-76, 0, 8), 0.12],
	["l", Vector3(0.18, -0.30, -0.44), Vector3(-30, 10, -10), Vector3(0.16, 0.06, -0.54), Vector3(30, 0, -20), -0.18],
	["ambas", Vector3(0.10, -0.06, -0.30), Vector3(10, 40, 70), Vector3(0.30, -0.12, -0.54), Vector3(-10, -30, -40), 0.0],
	["l", Vector3(0.10, 0.08, -0.34), Vector3(20, 30, 80), Vector3(0.20, -0.02, -0.50), Vector3(0, 0, 0), -0.1],
	["ambas", Vector3(0.26, 0.14, -0.40), Vector3(30, 0, 60), Vector3(0.14, -0.30, -0.52), Vector3(-40, 20, 30), 0.0]]

const M := {"lente": "firma_mentalista_lente", "mancha": "firma_mentalista_mancha", "eco": "firma_mentalista_eco"}

static func huella(i: int) -> String:
	return "men_%s|%s|%s" % HUELLAS[i]

static func materiales() -> Array[Material]:
	var out: Array[Material] = []
	for k: String in M:
		out.append(VfxLib.mat(M[k]))
	return out

static func _color(spec: SpellSpec) -> Color:
	return {&"oscuridad": Color("8a3fd0"), &"gravedad": Color("5a6cff"), &"arcano": Color("e05ac0")}.get(spec.element, Color("8f8cff"))

static func _p(parent: Node3D, i: int, spec: SpellSpec, mesh: Mesh, xf := Transform3D.IDENTITY, materia := "") -> MeshInstance3D:
	var m := materia if materia != "" else String(HUELLAS[i][2])
	return Firma.pieza(parent, mesh, VfxLib.mat(M[m]), xf, {&"col": _color(spec)})

# ---------------- mallas ----------------

static func _quad() -> Mesh:
	return VfxLib.mesh(&"quad")

## Silueta de persona: cabeza, tronco, brazos y piernas, de 0 a 1,8 m.
static func _silueta() -> Mesh:
	return G.cintas("silueta", func() -> Array:
		var cabeza := G.curva(10, func(u: float) -> Vector3: return Vector3(cos(u * TAU) * 0.11, 1.63 + sin(u * TAU) * 0.13, 0))
		return [cabeza, PackedVector3Array([Vector3(0, 1.48, 0), Vector3(0, 0.82, 0)]),
			PackedVector3Array([Vector3(-0.34, 0.8, 0), Vector3(-0.22, 1.36, 0), Vector3(0.22, 1.36, 0), Vector3(0.34, 0.8, 0)]),
			PackedVector3Array([Vector3(-0.2, 0, 0), Vector3(0, 0.82, 0), Vector3(0.2, 0, 0)])], 0.14)

## Ojo: almendra con iris.
static func _ojo() -> Mesh:
	return G.cintas("ojo", func() -> Array:
		return [G.curva(24, func(u: float) -> Vector3:
				var a := u * TAU
				return Vector3(cos(a), sin(a) * absf(sin(a)) * 0.55, 0)),
			G.anillo(10, 0.3)], 0.1)

static func _firma(i: int) -> Mesh:
	match i:
		0, 4, 1, 18: return G.cinta("aro_ancho", G.anillo(28), 0.24)
		2, 28: return _silueta()
		3: return G.poli(6, 0.4)
		5: return G.cinta("aguja", PackedVector3Array([Vector3(0, 0, 1), Vector3(0, 0, -1)]), 0.09, true)
		6, 19: return _ojo()
		7: return G.cinta("ola", G.anillo(36), 0.16)
		8: return G.cinta("espejo", G.curva(24, func(u: float) -> Vector3: return Vector3(cos(u * TAU) * 0.6, sin(u * TAU), 0)), 0.14)
		9: return G.cinta("arco_roto", G.curva(12, func(u: float) -> Vector3: return Vector3(cos(u * 1.7), sin(u * 1.7), 0)), 0.18, false, 0.8)
		10: return G.cinta("chevron", PackedVector3Array([Vector3(-0.7, 0, -0.5), Vector3(0, 0, 0.3), Vector3(0.7, 0, -0.5)]), 0.2, true)
		11, 13, 14, 20, 27: return _quad() if i == 11 else (
			G.cinta("venda", G.curva(28, func(u: float) -> Vector3: return Vector3(cos(u * TAU), sin(u * TAU * 2.0) * 0.08, sin(u * TAU))), 0.001, true) if i == 13 else (
			G.cinta("brazo_espiral", G.curva(30, func(u: float) -> Vector3: return Vector3(cos(u * TAU * 1.6), sin(u * TAU * 1.6), 0) * (0.1 + u * 0.9)), 0.16) if i in [14, 27] else
			G.cinta("garfio", G.curva(20, func(u: float) -> Vector3: return Vector3(sin(u * 4.4) * 0.6, 0.9 - u * 1.5 + sin(u * PI) * 0.35, 0)), 0.2)))
		12: return G.cinta("boca", G.curva(14, func(u: float) -> Vector3: return Vector3(u * 2.0 - 1.0, sin(u * PI) * 0.45 + sin(u * 22.0) * 0.05, 0)), 0.13)
		15: return G.cintas("foto", func() -> Array:
			return [G.anillo(4, 1.0, 0.0, PI / 4.0), G.anillo(8, 0.2), PackedVector3Array([Vector3(-0.45, -0.6, 0), Vector3(0, -0.2, 0), Vector3(0.45, -0.6, 0)])], 0.1)
		16: return G.cinta("punta", PackedVector3Array([Vector3(-1, 0, 0.6), Vector3(0, 0, -1), Vector3(1, 0, 0.6), Vector3(0, 0, 0.15), Vector3(-1, 0, 0.6)]), 0.2, true)
		17: return G.cinta("lazo", G.curva(40, func(u: float) -> Vector3:
			var a := u * TAU
			var r := 1.0 + 0.18 * sin(a * 7.0)
			return Vector3(maxf(0.0, cos(a) * 0.8 + 0.45) * r * 0.7, sin(a) * r * 0.8, 0)), 0.09)
		21: return G.cinta("flecha_alta", PackedVector3Array([Vector3(0, -1, 0), Vector3(0, 1, 0), Vector3(-0.35, 0.55, 0), Vector3(0, 1, 0), Vector3(0.35, 0.55, 0)]), 0.12, true)
		22: return G.cintas("vidrio", func() -> Array:
			return [PackedVector3Array([Vector3(-0.8, -0.3, 0), Vector3(0.1, 0.9, 0), Vector3(0.6, -0.6, 0), Vector3(-0.8, -0.3, 0)]),
				PackedVector3Array([Vector3(0.1, 0.9, 0), Vector3(-0.05, 0, 0), Vector3(0.6, -0.6, 0)])], 0.08)
		23, 24, 29: return G.cintas("cubo", func() -> Array:
			var out: Array = []
			for eje in 3:
				for a: float in [-1.0, 1.0]:
					for b: float in [-1.0, 1.0]:
						var p := Vector3.ZERO
						p[(eje + 1) % 3] = a
						p[(eje + 2) % 3] = b
						var q := p
						p[eje] = -1.0
						q[eje] = 1.0
						out.append(PackedVector3Array([p, q]))
			return out, 0.09, true)
		25: return G.cintas("platillo", func() -> Array:
			return [PackedVector3Array([Vector3(-0.6, -0.8, 0), Vector3(0, 0, 0), Vector3(0.6, -0.8, 0)]),
				G.curva(10, func(u: float) -> Vector3: return Vector3((u - 0.5) * 1.4, -0.8 - sin(u * PI) * 0.3, 0))], 0.09)
		26: return G.cinta("barrote", PackedVector3Array([Vector3(0, -1, 0), Vector3(0, 1, 0)]), 0.09, true)
		_: return _quad()

# ---------------- gesto, carga, salida ----------------

static func gesto(i: int, _spec: SpellSpec) -> Dictionary:
	var g: Array = GESTOS[i % 5]
	var k := floorf(i / 5.0)
	var mover := Vector3(cos(i * 2.3) * 0.05, sin(i * 1.9) * 0.06, cos(i * 1.1) * 0.04)
	var torcer := Vector3(sin(i * 1.7) * 20.0, (k - 2.5) * 11.0, cos(i * 0.8) * 25.0)
	var lado: String = g[0]
	if i % 5 == 0 and k >= 3.0:
		lado = "l"
	var prep: Vector3 = g[1]
	var rot: Vector3 = g[2]
	var remate: Vector3 = g[3]
	remate += mover * 0.5
	var giro: Vector3 = g[4]
	giro += torcer * 0.4
	return Firma.armar_gesto(lado, [prep + mover, rot + torcer], [remate, giro],
		[remate + Vector3(0.02, -0.02, 0.05), giro * 0.8], Vector3(0.0, g[5], 0.0), [&"abierta", &"apunta", &"relajada"][i % 3])

## El aire de la mano se tuerce con la forma de la técnica.
static func carga(i: int, spec: SpellSpec, ancla: Node3D) -> VfxNode:
	var n := Firma.nodo(spec, 0.15)
	ancla.add_child(n)
	var cant := 1 + (i * 3) % 3
	var piezas: Array[MeshInstance3D] = []
	for k in cant:
		piezas.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, 0.01)))
	var modo := 5 if i == 28 else (i + i / 6) % 6
	var alto := 0.55 if i in [2, 28] else 1.0
	n.tracks.append(func(age: float, _d: float) -> void:
		var c := Firma.carga_de(n)
		var s := (0.035 + 0.05 * c) * clampf(age / 0.2, 0.0, 1.0) * alto
		for k in piezas.size():
			var a := TAU * k / piezas.size() + age * (1.4 + (i % 4) * 0.7)
			var pos := Vector3.ZERO
			var giro := Vector3.ZERO
			var e := s
			match modo:
				0: # se contrae hacia la palma, una y otra vez
					e = s * (2.2 - 1.6 * fposmod(age * 1.3 + float(k) / piezas.size(), 1.0))
					giro = Vector3(0, 0, i)
				1: # flota suspendido alrededor
					pos = Vector3(cos(a * 0.4), sin(age * 2.0 + k * 2.0) * 0.5, sin(a * 0.4)) * 0.1
					giro = Vector3(sin(age + k) * 0.3, a * 0.3, 0)
				2: # espejado: izquierda y derecha a la vez
					pos = Vector3((1.0 if k % 2 == 0 else -1.0) * (0.11 - 0.07 * c), 0.05 * k, 0)
					giro = Vector3(0, PI * (k % 2), sin(age * 4.0) * 0.4)
				3: # tumbos lentos
					pos = Vector3(0, 0.07 * (k - 1), 0)
					giro = Vector3(a * 0.7, a, k)
				4: # apilado que late
					pos = Vector3(0, (k - 1) * 0.06 + sin(age * 7.0 + k) * 0.015, 0)
					giro = Vector3(PI / 2.0, 0, a)
					e = s * (1.0 + 0.2 * k)
				_: # salta de lugar
					var q := floorf(age * 7.0) + k * 3.0
					pos = Vector3(sin(q * 2.4), sin(q * 3.7), sin(q * 1.3)) * 0.07 * (1.0 - 0.6 * c)
					giro = Vector3(0, 0, q)
			piezas[k].transform = Transform3D(Basis.from_euler(giro) * Basis.from_scale(Vector3.ONE * maxf(e, 0.001)), pos))
	return n

static func salida(i: int, spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	var n := Firma.nuevo(spec, desde + dir * 0.75, 0.26, 0.18)
	n.global_basis = G.mirar(dir)
	var aro := _p(n, i, spec, G.poli(3 + i % 2 * 25, 0.14), G.t(Vector3.ZERO, 0.03), "lente")
	var eco := _p(n, i, spec, _firma(i), G.t(Vector3.ZERO, 0.02))
	var chico := 0.4 if i in [2, 28] else 1.0
	n.tracks.append(func(age: float, _d: float) -> void:
		var u := age / 0.26
		aro.transform = G.t(Vector3(0, 0, -u * 0.3), 0.05 + 0.3 * u, Vector3(0, 0, i * 0.4))
		eco.transform = G.t(Vector3(0, -0.02, -u * 0.6), (0.06 + 0.1 * u) * chico, Vector3(0, 0, sin(i * 1.0) * u)))
	return n

## Maestría: rombos quietos en aro (uno por rango). Especialización: un polígono deformado detrás.
static func _rango(n: VfxNode, i: int, spec: SpellSpec, r: float) -> void:
	if spec.mastery <= 0:
		return
	var giro := Node3D.new()
	n.add_child(giro)
	for k in spec.mastery:
		var a := TAU * k / spec.mastery + PI / 2.0
		_p(giro, i, spec, G.poli(4, 0.4), G.t(Vector3(cos(a), sin(a), 0) * r, r * 0.14), "eco")
	if spec.path != "":
		_p(giro, i, spec, G.poli(3 + absi(hash(spec.path)) % 5, 0.09), G.t(Vector3.ZERO, r * 1.2), "lente")
	n.tracks.append(func(age: float, _d: float) -> void:
		giro.rotation.z = -age * 1.6)

# ---------------- proyectiles ----------------

static func proyectil(i: int, spec: SpellSpec) -> VfxNode:
	if spec.form != &"proyectil":
		return null
	var n := Firma.nodo(spec, 0.15)
	var c: Array[MeshInstance3D] = []
	var r := 0.2 + 0.015 * spec.tier
	match i:
		0: # pulso mental: lente con dos aros que respiran
			_p(n, i, spec, VfxLib.mesh(&"sphere"), G.t(Vector3.ZERO, r * 0.8), "lente")
			for k in 2:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 2:
					c[k].transform = G.t(Vector3(0, 0, r * k), r * (1.2 + 0.6 * sin(age * 12.0 + PI * k))))
		5: # aguja psíquica: larguísima, con aros enhebrados que la recorren
			_p(n, i, spec, _firma(i), Transform3D(Basis.from_scale(Vector3(r, r, r * 4.0)), Vector3.ZERO))
			for k in 3:
				c.append(_p(n, i, spec, G.poli(10, 0.14), G.t(Vector3.ZERO, r * 0.5), "lente"))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var u := fposmod(age * 3.0 + k / 3.0, 1.0)
					c[k].transform = G.t(Vector3(0, 0, (u * 2.0 - 1.0) * r * 3.6), r * (0.3 + 0.5 * sin(u * PI))))
		10: # vector inverso: galones que apuntan atrás y corren al revés
			for k in 3:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var u := fposmod(age * 2.4 + k / 3.0, 1.0)
					c[k].transform = G.t(Vector3(0, 0, (u - 0.4) * r * 5.0), r * (1.5 - u), Vector3(0, 0, k * 0.5)))
		15: # fragmentos de memoria: fotos sueltas dando tumbos
			for k in 3:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var a := TAU * k / 3.0 + age * 3.0
					c[k].transform = G.t(Vector3(cos(a) * r, sin(a) * r, k * r * 0.8), r * 0.9, Vector3(age * 5.0 + k, age * 3.0, a)))
		20: # duda: dos garfios espejados que no se deciden
			for k in 2:
				c.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, r), "eco"))
			var fondo := _p(n, i, spec, _quad(), G.t(Vector3(0, 0, r * 0.5), r * 1.8))
			n.tracks.append(func(age: float, _d: float) -> void:
				var vacila := sin(age * 7.0)
				for k in 2:
					var lado := 1.0 if k == 0 else -1.0
					c[k].transform = Transform3D(Basis.from_scale(Vector3(lado * r * 1.3, r * 1.3, r * 1.3)), Vector3(lado * r * (0.3 + 0.8 * absf(vacila)), 0, 0))
				fondo.rotation.z = vacila * 0.6)
		25: # juicio interior: balanza que se inclina
			var viga := Node3D.new()
			n.add_child(viga)
			c.append(_p(viga, i, spec, G.cinta("viga", PackedVector3Array([Vector3(-1, 0, 0), Vector3(1, 0, 0)]), 0.09, true), G.t(Vector3.ZERO, r * 1.8)))
			c.append(_p(n, i, spec, G.cinta("pie_balanza", PackedVector3Array([Vector3.ZERO, Vector3(0, -1, 0)]), 0.09, true), G.t(Vector3.ZERO, r * 1.2)))
			c.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, r)))
			c.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, r)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var a := sin(age * 6.0) * 0.45
				viga.rotation.z = a
				for k in 2:
					var lado := 1.0 if k == 0 else -1.0
					c[k + 2].position = Vector3(cos(a) * lado, sin(a) * lado, 0) * r * 1.8)
		2: # falso enemigo: una silueta que viene flotando y se desdobla
			for k in 3:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var lado := (k - 1) * r * 1.3 * absf(sin(age * 5.0))
					c[k].transform = G.t(Vector3(lado, -r * 2.2, absf(k - 1) * r), r * (2.4 if k == 1 else 1.9)))
		7: # onda expansiva: dona compacta de aire que gira de canto
			c.append(_p(n, i, spec, VfxLib.mesh(&"torus"), G.t(Vector3.ZERO, r), "lente"))
			c.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, r)))
			n.tracks.append(func(age: float, _d: float) -> void:
				c[0].transform = G.t(Vector3.ZERO, r * 1.5, Vector3(PI / 2.0 + sin(age * 9.0) * 0.4, age * 4.0, 0))
				c[1].transform = G.t(Vector3(0, 0, r * 0.6), r * (1.0 + fposmod(age * 3.0, 1.0))))
		12: # eco de pánico: bocas anidadas que tiemblan
			for k in 4:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 4:
					var tiembla := Vector3(sin(age * 47.0 + k), sin(age * 53.0 + k), 0) * r * 0.16
					var s := r * (0.7 + 0.4 * k)
					c[k].transform = Transform3D(Basis.from_scale(Vector3(s, s * (1.0 if k % 2 == 0 else -1.0), s)), tiembla + Vector3(0, 0, k * r * 0.8)))
		17: # estallido cerebral: dos lazos plegados, espejados, que laten
			for k in 2:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var s := r * (1.4 + 0.3 * maxf(0.0, sin(age * 16.0)))
				for k in 2:
					c[k].transform = Transform3D(Basis(Vector3.UP, sin(age * 3.0) * 0.5) * Basis.from_scale(Vector3(s if k == 0 else -s, s, s)), Vector3.ZERO))
		22: # fractura espacial: vidrios que no terminan de encajar
			for k in 5:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var q := floorf(age * 14.0)
				for k in 5:
					var a := TAU * k / 5.0
					c[k].transform = G.t(Vector3(cos(a), sin(a), sin(q + k * 2.0) * 0.6) * r * 0.8, r * 0.9, Vector3(0, sin(q * 1.3 + k) * 0.7, a + q * 0.2 * (k % 2))))
		27: # delirio: disco de espirales descentradas
			for k in 3:
				c.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, r), "eco"))
			c.append(_p(n, i, spec, _quad(), G.t(Vector3(0, 0, r * 0.3), r * 1.6)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var a := age * (5.0 + k * 3.0)
					c[k].transform = G.t(Vector3(cos(a), sin(a), 0) * r * 0.45, r * 1.2, Vector3(0, 0, -a * 1.6)))
		_:
			n.free()
			return null
	_rango(n, i, spec, r * 2.0)
	n.glow(_color(spec), 0.8, 2.5)
	return n

# ---------------- rayos ----------------

static func rayo(i: int, spec: SpellSpec, desde: Vector3, hasta: Vector3) -> VfxNode:
	if spec.form != &"rayo":
		return null
	var n := Firma.nuevo(spec, desde, 0.6, 0.25)
	var largo := maxf(desde.distance_to(hasta), 0.1)
	n.global_basis = G.mirar(hasta - desde)
	var c: Array[MeshInstance3D] = []
	var w := 0.3 + 0.03 * spec.tier
	var cuantos := clampi(int(largo / 1.1), 3, 16)
	match i:
		1: # suspensión: aros horizontales a lo largo de la mirada que van subiendo
			for k in cuantos:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in c.size():
					var u := (k + 1.0) / c.size()
					c[k].transform = Transform3D(G.plano(w * (0.5 + 0.5 * u)), Vector3(0, -0.4 + age * (0.5 + 1.8 * u), -largo * u)))
		6: # mirada perdida: un par de ojos viaja hasta la víctima, las pupilas erran
			for k in 2:
				c.append(_p(n, i, spec, _firma(i)))
				_p(c[k], i, spec, G.poli(8, 0.5), G.t(Vector3.ZERO, 0.13), "lente")
			_p(n, i, spec, G.cinta("mirada", PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -1)]), 0.05, true), Transform3D(Basis.from_scale(Vector3(1, 1, largo)), Vector3.ZERO), "lente")
			n.tracks.append(func(age: float, _d: float) -> void:
				var u := clampf(age / 0.25, 0.1, 1.0)
				for k in 2:
					var lado := 1.0 if k == 0 else -1.0
					c[k].position = Vector3(lado * 0.42, 0.1, -largo * u)
					c[k].scale = Vector3.ONE * 0.34
					(c[k].get_child(0) as Node3D).position = Vector3(sin(age * 17.0) * 0.3 * lado, cos(age * 13.0) * 0.14, 0))
		11: # laguna mental: huecos de tinta que van borrando el camino
			for k in cuantos:
				c.append(_p(n, i, spec, _firma(i), G.t(Vector3(sin(k * 4.0) * 0.18, cos(k * 3.0) * 0.14, -largo * (k + 0.7) / cuantos), 0.01)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in c.size():
					var u := clampf((age - 0.025 * k) / 0.15, 0.0, 1.0)
					c[k].scale = Vector3.ONE * maxf(0.01, w * 1.5 * u)
					c[k].set_instance_shader_parameter(&"grow", 1.0 - maxf(0.0, age - 0.3) * 2.6))
		16: # mandato: una cuña de aire con punta enorme embiste en línea recta
			c.append(_p(n, i, spec, _firma(i)))
			var asta := _p(n, i, spec, G.cinta("asta", PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -1)]), 0.3, true))
			n.tracks.append(func(age: float, _d: float) -> void:
				var u := clampf(age / 0.18, 0.05, 1.0)
				c[0].transform = G.t(Vector3(0, 0, -largo * u), 0.7 + maxf(0.0, age - 0.18) * 1.5)
				asta.transform = Transform3D(Basis.from_scale(Vector3(1, 1, largo * u)), Vector3.ZERO))
		21: # ascenso forzado: corre por el piso y sube a plomo con flechas
			var caida := 1.3
			_p(n, i, spec, G.cinta("escuadra", PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -1), Vector3(0, 1, -1)]), 0.09, true),
				Transform3D(Basis.from_scale(Vector3(1.0, caida * 2.4, largo)), Vector3(0, -caida, 0)))
			for k in 4:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 4:
					var a := TAU * k / 4.0
					var u := fposmod(age * 2.2 + k * 0.25, 1.0)
					c[k].transform = G.t(Vector3(cos(a) * 0.55, -caida + u * 2.8, -largo + sin(a) * 0.55), 0.32))
		26: # prisión mental: barras punteadas que corren hasta la víctima
			var tramos := clampi(int(largo / 0.6), 3, 24)
			for k in tramos:
				c.append(_p(n, i, spec, G.cinta("guion", PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -1)]), 0.1, true),
					Transform3D(Basis.from_scale(Vector3(1, 1, largo / tramos * 0.5)), Vector3(0, 0, -largo * k / tramos))))
			for k in 2:
				_p(n, i, spec, G.poli(4, 0.12), G.t(Vector3(0, 0, -largo), 0.45 + 0.2 * k, Vector3(0, 0, k * PI / 4.0)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in c.size():
					c[k].position.z = -largo * fposmod((k + age * 9.0) / c.size(), 1.0))
		_:
			n.queue_free()
			return null
	_rango(n, i, spec, 0.35)
	n.glow(_color(spec), 1.0, 3.0, Vector3(0, 0, -largo), 0.5)
	return n

static func haz(_i: int, _spec: SpellSpec) -> VfxNode:
	return null

# ---------------- impactos ----------------

## Golpe sobre la víctima, propio de cada disparo y cada mirada.
static func impacto(i: int, spec: SpellSpec, pos: Vector3, normal: Vector3) -> VfxNode:
	var n := Firma.nuevo(spec, pos, 0.9, 0.35)
	n.global_basis = G.mirar(normal if normal.length_squared() > 0.001 else Vector3.BACK)
	var c: Array[MeshInstance3D] = []
	match i % 5:
		3, 4: # solo los escudos y pozos no golpean de cerca
			pass
		_:
			var cant: int = {0: 3, 5: 4, 10: 4, 15: 4, 20: 2, 25: 2, 1: 5, 6: 2, 11: 3, 16: 3, 21: 4, 26: 8}.get(i, 3)
			for k in cant:
				c.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, 0.01)))
	n.tracks.append(func(age: float, _d: float) -> void:
		var u := 1.0 - pow(1.0 - clampf(age / 0.3, 0.0, 1.0), 2.0)
		for k in c.size():
			var a := TAU * k / c.size()
			var xf := G.t(Vector3.ZERO, 0.3)
			match i:
				0: xf = G.t(Vector3(0, 0, -0.1 * k), (0.25 + 0.3 * k) * u)
				5: xf = Transform3D(Basis(Vector3.BACK, a) * Basis(Vector3.RIGHT, 0.5) * Basis.from_scale(Vector3(0.3, 0.3, 0.55 - 0.3 * u)), Vector3(cos(a), sin(a), 0) * 0.3 * (1.0 - u))
				10: xf = G.t(Vector3(0, 0, -u * 0.8 + k * 0.18), 0.42 - 0.07 * k, Vector3(0, 0, a))
				15: xf = G.t(Vector3(cos(a) * u * 0.8, sin(a) * u * 0.8 - age * age, 0), 0.2, Vector3(age * 6.0 + k, age * 4.0, a))
				20: xf = Transform3D(Basis.from_scale(Vector3(0.6 if k == 0 else -0.6, 0.6, 0.6)), Vector3((0.9 - 0.75 * u) * (1.0 if k == 0 else -1.0), 0, 0))
				25: xf = G.t(Vector3(0.6 if k == 0 else -0.6, (0.5 if k == 0 else -0.5) * u * sin(minf(age * 9.0, PI / 2.0)) + 0.4, 0), 0.45)
				1: xf = Transform3D(G.plano(0.6 - 0.07 * k), Vector3(0, -0.9 + fposmod(age * 2.0 + k * 0.2, 1.0) * 2.0, 0))
				6: xf = G.t(Vector3(0, 0.1 + 0.5 * k, 0), 0.45 * u, Vector3(0, 0, age * (5.0 if k == 0 else -5.0)))
				11: xf = G.t(Vector3(cos(a) * 0.35, sin(a) * 0.35 + 0.2, 0), maxf(0.01, 0.55 * u - age * 0.2))
				16: xf = G.t(Vector3(0, 0, -u * (0.4 + 0.4 * k)), 0.5 - 0.1 * k)
				21: xf = G.t(Vector3(cos(a) * 0.5, -0.8 + u * 1.6, sin(a) * 0.5), 0.5)
				26: xf = G.t(Vector3(cos(a) * 0.55, (1.0 - u) * 2.0 - 0.1, sin(a) * 0.55), 0.9)
			c[k].transform = xf)
	_rango(n, i, spec, 0.55)
	if normal.y > 0.7 and i % 5 < 3:
		_resto(i, spec, pos, 0.55)
	return n

## Lo que queda en el piso: una onda detenida en el aire (o una mancha simétrica para lo oscuro).
static func _resto(i: int, spec: SpellSpec, pos: Vector3, r: float) -> void:
	var y := SpellVfx.floor_y(pos, 2.5)
	if is_nan(y):
		return
	var n := Firma.nuevo(spec, Vector3(pos.x, y + 0.04, pos.z), 2.4, 1.3)
	if spec.element == &"oscuridad" or i % 2 == 1:
		_p(n, i, spec, _quad(), Transform3D(G.plano(r, i * 0.7), Vector3.ZERO), "mancha")
	else:
		for k in 2 + i % 3:
			_p(n, i, spec, G.poli(20 + i % 7, 0.06), Transform3D(G.plano(r * (1.0 - 0.27 * k)), Vector3(0, 0.02 * k, 0)), "lente")

# ---------------- pozos (zona 2 s) ----------------

static func zona(i: int, spec: SpellSpec) -> VfxNode:
	if spec.form != &"area":
		return null
	var n := Firma.nodo(spec)
	var r := maxf(spec.radius, 0.5)
	var c: Array[MeshInstance3D] = []
	match i:
		4: # pozo de presión: aros apilados que bajan en embudo
			for k in 6:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 6:
					var u := fposmod(age * 0.8 + k / 6.0, 1.0)
					c[k].transform = Transform3D(G.plano(r * (1.0 - 0.8 * u)), Vector3(0, 2.4 * (1.0 - u) + 0.1, 0)))
		9: # órbita rota: arcos inclinados que no cierran, con piedras suspendidas
			for k in 5:
				c.append(_p(n, i, spec, _firma(i)))
				var roca := VfxElements.rock(c[k], &"gravedad", 0.09, Vector3(1, 0, 0))
				roca.scale = Vector3.ONE * 0.08
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 5:
					c[k].transform = Transform3D(Basis(Vector3.UP, age * (1.5 + 0.4 * k) + k) * Basis(Vector3.RIGHT, -PI / 2.0 + 0.35 * sin(k * 2.0))
						* Basis.from_scale(Vector3.ONE * r * (0.4 + 0.15 * k)), Vector3(0, 0.4 + 0.22 * k, 0)))
		14: # horizonte de sucesos: disco negro y brazos que caen en espiral
			c.append(_p(n, i, spec, _quad(), Transform3D(G.plano(r * 0.75), Vector3(0, 0.05, 0))))
			for k in 4:
				c.append(_p(n, i, spec, _firma(i), Transform3D.IDENTITY, "lente"))
			c.append(_p(n, i, spec, VfxLib.mesh(&"sphere"), G.t(Vector3(0, 1.0, 0), 0.5), "lente"))
			n.tracks.append(func(age: float, _d: float) -> void:
				c[0].set_instance_shader_parameter(&"grow", clampf(age * 2.0, 0.2, 1.3))
				for k in 4:
					c[k + 1].transform = Transform3D(G.plano(r, TAU * k / 4.0 - age * 3.5), Vector3(0, 0.1, 0))
				c[5].transform = G.t(Vector3(0, 1.0, 0), 0.35 + 0.2 * age))
		19: # pesadilla colectiva: una ronda de siluetas que se cierra y el ojo que empieza a abrirse
			for k in 8:
				c.append(_p(n, i, spec, _silueta(), Transform3D.IDENTITY, "eco"))
			var mancha := _p(n, i, spec, _quad(), Transform3D(G.plano(r), Vector3(0, 0.04, 0)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var rr := r * (1.0 - 0.3 * clampf(age / 2.0, 0.0, 1.0))
				for k in 8:
					var a := TAU * k / 8.0 + age * 0.3
					c[k].transform = Transform3D(Basis(Vector3.UP, PI / 2.0 - a), Vector3(cos(a) * rr, sin(age * 3.0 + k) * 0.08, sin(a) * rr))
				mancha.set_instance_shader_parameter(&"grow", clampf(age, 0.3, 1.2)))
		24: # colapso: marcos cúbicos que se encogen uno dentro de otro
			for k in 4:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 4:
					var u := fposmod(age * 0.7 + k / 4.0, 1.0)
					c[k].transform = G.t(Vector3(0, 1.1, 0), r * 0.75 * (1.0 - u) + 0.1, Vector3(age * (0.6 + 0.2 * k), age + k, 0)))
		29: # cielo invertido: una reja en el cielo y piedras que caen hacia arriba
			for k in 9:
				c.append(_p(n, i, spec, G.poli(4, 0.04, 0.0, PI / 4.0), Transform3D(G.plano(r * 0.42), Vector3((k % 3 - 1) * r * 0.6, 3.2, (k / 3 - 1) * r * 0.6))))
			var rocas: Array[MeshInstance3D] = []
			for k in 8:
				rocas.append(VfxElements.rock(n, &"gravedad", 0.11, Vector3.ZERO))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 8:
					var a := k * 2.399
					var u := fposmod(age * 0.6 + k / 8.0, 1.0)
					rocas[k].position = Vector3(cos(a) * r * 0.75, u * u * 3.0, sin(a) * r * 0.75)
				for k in 9:
					c[k].position.y = 3.2 - 0.5 * clampf(age / 2.0, 0.0, 1.0) + sin(age * 4.0 + k) * 0.06)
		_:
			n.free()
			return null
	_rango(n, i, spec, r * 0.5)
	n.glow(_color(spec), 1.2, r * 2.0, Vector3(0, 1.0, 0))
	return n

# ---------------- estallidos (ecos y pozos) ----------------

static func estallido(i: int, spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	var fila := i % 5
	if fila != 2 and fila != 4:
		return null
	var suelo := Firma.piso(pos)
	var n := Firma.nuevo(spec, suelo, 1.3, 0.45)
	var c: Array[MeshInstance3D] = []
	var cant: int = {2: 7, 7: 3, 12: 9, 17: 12, 22: 14, 27: 6, 4: 3, 9: 8, 14: 2, 19: 2, 24: 3, 29: 9}[i]
	for k in cant:
		var mesh := _firma(i)
		var materia := ""
		match i:
			4: mesh = G.cinta("ola", G.anillo(36), 0.16)
			14: mesh = G.cinta("rendija", PackedVector3Array([Vector3.ZERO, Vector3.UP]), 0.1, true) if k == 0 else _firma(7)
			17: mesh = G.cinta("neurona", G.curva(8, func(u: float) -> Vector3: return Vector3(u, sin(u * 11.0) * 0.07 * u + u * u * 0.25, 0)), 0.05, true)
			19: materia = "eco" if k == 1 else "mancha"
			29: mesh = G.cinta("columna_men", PackedVector3Array([Vector3.ZERO, Vector3.UP]), 0.16, true)
		if i == 19 and k == 0:
			mesh = _quad()
		var lente := "lente" if i in [4, 14, 29] else materia
		c.append(_p(n, i, spec, mesh, G.t(Vector3.ZERO, 0.01), lente))
	n.tracks.append(func(age: float, _d: float) -> void:
		var u := 1.0 - pow(1.0 - clampf(age / 0.3, 0.0, 1.0), 3.0)
		for k in c.size():
			var a := TAU * k / c.size()
			var rad := Vector3(cos(a), 0, sin(a))
			var xf := Transform3D.IDENTITY
			match i:
				2: # dobles que aparecen alrededor y se deshacen hacia arriba
					var q := Vector3.ZERO if k == 0 else rad * radio * 0.75
					xf = Transform3D(Basis(Vector3.UP, PI / 2.0 - a) * Basis.from_scale(Vector3(1, maxf(0.01, u + maxf(0.0, age - 0.7)), 1)), q)
				7: xf = Transform3D(G.plano(maxf(0.05, radio * u * (1.0 - 0.18 * k))), Vector3(0, 0.15 + 0.35 * k, 0))
				12: # tres tandas de arcos temblorosos
					var tanda := int(k / 3)
					var v := clampf((age - tanda * 0.18) / 0.35, 0.0, 1.0)
					var b := TAU * (k % 3) / 3.0 + tanda * 0.7
					var s := maxf(0.01, radio * v)
					xf = Transform3D(Basis(Vector3.UP, PI / 2.0 - b) * Basis.from_scale(Vector3(s * 0.6, s * 0.6, s * 0.6)), Vector3(cos(b), 0.5, sin(b)) * s * Vector3(1, 1, 1) + Vector3(sin(age * 60.0 + k), 0, 0) * 0.05)
				17: xf = Transform3D(Basis(Vector3.UP, a * 2.0) * Basis(Vector3.BACK, sin(k * 1.7) * 0.7) * Basis.from_scale(Vector3.ONE * maxf(0.01, radio * u)), Vector3(0, 0.9, 0))
				22: # los vidrios se separan y quedan suspendidos, desencajados
					var y := 1.0 - 2.0 * (k + 0.5) / c.size()
					var d := Vector3(cos(k * 2.399) * sqrt(1.0 - y * y), y * 0.6, sin(k * 2.399) * sqrt(1.0 - y * y))
					xf = G.t(Vector3(0, 1.1, 0) + d * radio * u, radio * 0.22, Vector3(k, k * 2.0, floorf(age * 8.0) * 0.25))
				27: xf = G.t(rad * radio * 0.62 + Vector3(sin(age * 7.0 + k), 1.0 + 0.3 * sin(age * 5.0 + k), 0), radio * 0.28 * u, Vector3(0, a, age * (7.0 if k % 2 == 0 else -7.0)))
				4: xf = Transform3D(G.plano(maxf(0.05, radio * (1.0 - 0.2 * k))), Vector3(0, maxf(0.06, (2.4 + 0.3 * k) * (1.0 - clampf(age / 0.18, 0.0, 1.0))), 0))
				9: xf = Transform3D(Basis(Vector3.UP, a + age * 3.0) * Basis(Vector3.RIGHT, -PI / 2.0 + sin(k * 2.0) * u) * Basis.from_scale(Vector3.ONE * radio * (0.3 + 0.6 * u)), rad * u * radio * 0.4 + Vector3(0, 0.7, 0))
				14: xf = Transform3D(Basis.from_scale(Vector3(maxf(0.05, 1.0 - age * 1.6), radio * 1.4, 1.0)), Vector3.ZERO) if k == 0 else Transform3D(G.plano(maxf(0.05, radio * u)), Vector3(0, 0.1, 0))
				19:
					if k == 0:
						xf = Transform3D(G.plano(radio), Vector3(0, 0.05, 0))
					else:
						var cam := n.get_viewport().get_camera_3d()
						var yaw := cam.global_rotation.y if cam else 0.0
						xf = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(radio * 0.7, maxf(0.02, radio * 0.7 * u), radio * 0.7)), Vector3(0, 2.0, 0))
				24: # implosión: cubos al punto y un golpe cuadrado
					var v := clampf(age / 0.16, 0.0, 1.0)
					var s := radio * (1.0 - v) * (1.0 - 0.25 * k) + 0.05 if age < 0.16 else radio * (age - 0.16) * (2.2 - 0.5 * k)
					xf = G.t(Vector3(0, 1.1, 0), minf(s, radio), Vector3(k * 0.8, k * 0.5, 0))
				29: # columnas que se desploman del cielo en cuadrícula
					var p := Vector3((k % 3 - 1) * radio * 0.55, 0, (k / 3 - 1) * radio * 0.55)
					var cae := clampf((age - 0.02 * k) / 0.12, 0.0, 1.0)
					xf = Transform3D(Basis.from_scale(Vector3(1, maxf(0.05, 3.5 * cae * (1.0 - maxf(0.0, age - 0.5))), 1)), p + Vector3(0, 3.5 * (1.0 - cae), 0))
			c[k].transform = xf)
	_rango(n, i, spec, radio * 0.5)
	n.glow(_color(spec), 2.0, radio * 1.5 + 1.0, Vector3(0, 1.0, 0), 0.6)
	_resto(i, spec, suelo + Vector3.UP * 0.5, radio)
	VfxLib.shake(0.22, 0.22)
	return n

## El golpe de los pozos se dibuja en estallido (llegan juntos).
static func pulso(i: int, spec: SpellSpec, pos: Vector3, _radio: float) -> VfxNode:
	return Firma.nada(spec, pos) if i % 5 == 4 else null

# ---------------- barreras ----------------

static func escudo(i: int, spec: SpellSpec) -> VfxNode:
	if spec.form != &"escudo":
		return null
	var n := Firma.nodo(spec)
	var r := maxf(spec.radius, 0.9)
	var c: Array[MeshInstance3D] = []
	match i:
		3: # mente blindada: ocho lentes que encastran alrededor de la cabeza
			for k in 8:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var cierra := clampf(age / 0.35, 0.0, 1.0)
				for k in 8:
					var a := TAU * k / 8.0
					var rr := r * (1.6 - 0.75 * cierra)
					c[k].transform = Transform3D(Basis(Vector3.UP, PI / 2.0 - a) * Basis(Vector3.RIGHT, -0.5 if k % 2 == 0 else 0.0) * Basis.from_scale(Vector3.ONE * r * 0.33),
						Vector3(cos(a) * rr, 0.75 if k % 2 == 0 else 0.3, sin(a) * rr)))
		8: # espejo de miedo: tres espejos ovalados con alguien adentro
			for k in 3:
				c.append(_p(n, i, spec, _firma(i)))
				_p(c[k], i, spec, _silueta(), G.t(Vector3(0, -0.75, 0), 0.8), "mancha" if k == 1 else "eco")
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var a := TAU * k / 3.0 + age * 0.9
					c[k].transform = Transform3D(Basis(Vector3.UP, PI / 2.0 - a) * Basis.from_scale(Vector3.ONE * 0.65 * clampf(age / 0.3, 0.05, 1.0)), Vector3(cos(a) * r, 0, sin(a) * r)))
		13: # bloqueo sensorial: tres vendas que envuelven ojos, oídos y boca
			for k in 3:
				c.append(_p(n, i, spec, G.cinta("banda", G.curva(32, func(u: float) -> Vector3: return Vector3(cos(u * TAU), 0, sin(u * TAU))), 0.001), Transform3D.IDENTITY, "lente"))
				_p(c[k], i, spec, Firma.malla("g_faja", func() -> Mesh:
					var m := CylinderMesh.new()
					m.top_radius = 1.0
					m.bottom_radius = 1.0
					m.height = 1.0
					m.radial_segments = 24
					m.cap_top = false
					m.cap_bottom = false
					return m), Transform3D(Basis.from_scale(Vector3(1, 0.12, 1)), Vector3.ZERO), "mancha")
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var v := clampf((age - k * 0.08) / 0.3, 0.0, 1.0)
					c[k].transform = Transform3D(Basis(Vector3.UP, age * (1.0 if k % 2 == 0 else -1.4)) * Basis(Vector3.BACK, 0.12 * (k - 1)) * Basis.from_scale(Vector3.ONE * r * (1.5 - 0.6 * v)), Vector3(0, 0.75 - 0.55 * k, 0)))
		18: # repulsión: aros que salen del cuerpo en serie y empujan
			for k in 4:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 4:
					var u := fposmod(age * 1.1 + k / 4.0, 1.0)
					c[k].transform = Transform3D(G.plano(maxf(0.05, r * u * 1.1)), Vector3(0, -0.6 + 0.3 * k, 0)))
		23: # barrera inercial: cubos clavados en el aire, inmóviles
			for k in 10:
				var a := k * 2.399
				var y := -0.6 + 1.5 * fposmod(k * 0.618, 1.0)
				c.append(_p(n, i, spec, _firma(i), G.t(Vector3(cos(a) * r, y, sin(a) * r), 0.01, Vector3(k, a, 0))))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 10:
					c[k].scale = Vector3.ONE * 0.11 * clampf((age - k * 0.02) / 0.1, 0.05, 1.0))
		28: # reflejo imposible: dobles cabeza abajo girando
			for k in 4:
				c.append(_p(n, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 4:
					var a := TAU * k / 4.0 - age * 1.3
					var v := 1.0 if k % 2 == 0 else -1.0
					c[k].transform = Transform3D(Basis(Vector3.UP, PI / 2.0 - a) * Basis.from_scale(Vector3(0.75, 0.75 * v, 0.75)), Vector3(cos(a) * r, -1.0 if v > 0.0 else 1.0, sin(a) * r)))
		_:
			n.free()
			return null
	_rango(n, i, spec, r * 0.8)
	n.set_meta(&"fuerza", func(ratio: float) -> void:
		for k in c.size():
			c[k].visible = k < maxi(1, ceili(c.size() * clampf(ratio, 0.0, 1.0))))
	return n

static func golpe_escudo(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	if spec.form != &"escudo":
		return null
	var n := Firma.nuevo(spec, pos, 0.4, 0.25)
	var camara := n.get_viewport().get_camera_3d()
	if camara and camara.global_position.distance_squared_to(pos) > 0.01:
		n.global_basis = G.mirar(camara.global_position - pos)
	var a := _p(n, i, spec, _firma(i), G.t(Vector3.ZERO, 0.05))
	var onda := _p(n, i, spec, _firma(7), G.t(Vector3.ZERO, 0.05), "lente")
	var chico := 0.45 if i in [8, 28] else 1.0
	n.tracks.append(func(age: float, _d: float) -> void:
		a.transform = G.t(Vector3(sin(age * 70.0) * 0.04, -0.1, 0), (0.22 + age * 0.3) * chico)
		onda.transform = G.t(Vector3.ZERO, 0.08 + age * 1.8))
	return n

static func rotura(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	if spec.form != &"escudo":
		return null
	var n := Firma.nuevo(spec, pos, 1.0, 0.45)
	var c: Array[MeshInstance3D] = []
	for k in 9:
		c.append(_p(n, i, spec, _firma(i), G.t(Vector3.ZERO, 0.01)))
	var chico := 0.5 if i in [8, 28] else 1.0
	# Se rompe en cámara lenta: primero estalla y después queda flotando.
	n.tracks.append(func(age: float, _d: float) -> void:
		var u := 1.0 - exp(-age * 5.0)
		for k in 9:
			var a := k * 2.399
			var d := Vector3(cos(a), sin(k * 1.7) * 0.7, sin(a))
			c[k].transform = G.t(d * (0.5 + u * (1.4 + 0.1 * (i % 4))), 0.22 * chico * (1.0 - 0.4 * age), Vector3(k + u * 3.0, a, u * (i % 5))))
	return n

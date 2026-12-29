extends RefCounted
## Firmas del Arcano: geometría y elementos puros. Cada elemento con su materia (fuego que lame, cristal que
## crece, rayo quebrado, vacío) y lo arcano en trazos de sello. Las mallas son de largo o radio 1.
## Los constructores de mallas de abajo (sin estado) también los usa el Mentalista.

## [malla, movimiento, materia]
const HUELLAS := [
	["estrella4_cola", "zigzag", "llama"], ["rayo_horquillado", "parpadeo", "rayo"], ["placas_hex", "orbita", "trazo"],
	["lanza_cristales", "brota_en_linea", "cristal"], ["estrella5_columna", "cae", "llama"], ["jaula_tres_aros", "giroscopio", "trazo"],
	["trenza_doble", "se_retuerce", "vacio"], ["cristales_pies", "crece", "cristal"], ["doble_filamento_cuentas", "cuentas_corren", "rayo"],
	["icosaedro_puas", "se_infla", "trazo"], ["cabeza_cola_espiral", "cola_helicoidal", "cristal"], ["arco_nodos", "salta_nodos", "rayo"],
	["cortinas", "ondula", "vacio"], ["abanico_lenguas", "brota_cono", "llama"], ["cupula_disco", "implosiona", "vacio"],
	["dardo_aletas", "tonel_con_ecos", "trazo"], ["helice", "atornilla", "trazo"], ["corona_dientes", "giro_alto", "llama"],
	["haz_cubos", "desarma", "trazo"], ["hileras_cristal", "oleada", "cristal"], ["disco_medialunas", "medialunas_contrarias", "vacio"],
	["eslabones", "encadena", "cristal"], ["triangulos_fase", "parpadea_en_fase", "trazo"], ["rio_estrellas", "fluye", "trazo"],
	["columnas_nube", "descargas", "rayo"], ["racimo_esquirlas", "respira", "cristal"], ["poligonos_en_fila", "pulsa_en_secuencia", "trazo"],
	["constelacion_cupula", "rota_lento", "trazo"], ["tubo_anillos", "traga", "vacio"], ["triple_cascara", "detona_capas", "llama"]]

## [mano, preparación pos, rot, remate pos, rot, giro del torso]
const GESTOS := [
	["r", Vector3(0.24, -0.16, -0.36), Vector3(-10, 20, 30), Vector3(0.14, -0.14, -0.66), Vector3(-72, 0, 0), 0.2],
	["r", Vector3(0.30, 0.10, -0.36), Vector3(36, 10, 30), Vector3(0.10, -0.12, -0.62), Vector3(-80, -10, -14), 0.35],
	["l", Vector3(0.20, -0.20, -0.40), Vector3(20, 40, 40), Vector3(0.10, -0.06, -0.56), Vector3(0, 0, -70), -0.3],
	["ambas", Vector3(0.14, -0.20, -0.34), Vector3(-20, 0, 20), Vector3(0.09, -0.14, -0.64), Vector3(-82, 0, 0), 0.0],
	["ambas", Vector3(0.22, 0.16, -0.34), Vector3(50, 0, 34), Vector3(0.24, -0.34, -0.50), Vector3(-90, 20, 0), 0.0]]

const M := {"trazo": "firma_arcano_trazo", "llama": "firma_arcano_llama", "rayo": "firma_arcano_rayo", "vacio": "firma_arcano_vacio"}

# ---------------- mallas ----------------

## Cinta por una polilínea. UV.x 0..1 a lo largo, UV.y a lo ancho. `cruz` la duplica a 90° para que se vea de costado.
static func cinta(clave: String, puntos: PackedVector3Array, ancho: float, cruz := false, afina := 0.0) -> Mesh:
	return Firma.malla("g_" + clave, func() -> Mesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tira(st, puntos, ancho, cruz, afina)
		st.generate_normals()
		return st.commit())

## Varias polilíneas sueltas en una sola malla.
static func cintas(clave: String, armar: Callable, ancho: float, cruz := false) -> Mesh:
	return Firma.malla("g_" + clave, func() -> Mesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for puntos: PackedVector3Array in armar.call():
			_tira(st, puntos, ancho, cruz, 0.0)
		st.generate_normals()
		return st.commit())

static func _tira(st: SurfaceTool, p: PackedVector3Array, ancho: float, cruz: bool, afina: float) -> void:
	var n := p.size()
	for pasada in (2 if cruz else 1):
		var lados: Array[Vector3] = []
		for i in n:
			var d := p[mini(i + 1, n - 1)] - p[maxi(i - 1, 0)]
			var s := d.cross(Vector3.BACK)
			if s.length_squared() < 1e-6:
				s = d.cross(Vector3.UP)
			s = s.normalized()
			if pasada == 1:
				s = s.cross(d.normalized())
			lados.append(s * ancho * 0.5 * (1.0 - afina * i / (n - 1)))
		for i in n - 1:
			var u := float(i) / (n - 1)
			var v := float(i + 1) / (n - 1)
			var q := [[p[i] - lados[i], Vector2(u, 0)], [p[i] + lados[i], Vector2(u, 1)],
				[p[i + 1] + lados[i + 1], Vector2(v, 1)], [p[i + 1] - lados[i + 1], Vector2(v, 0)]]
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.set_uv(q[k][1])
				st.add_vertex(q[k][0])

## Vértices de un polígono (o estrella si r2 > 0) en el plano XY, cerrado.
static func anillo(lados: int, r := 1.0, r2 := 0.0, giro := 0.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	var total := lados * (2 if r2 > 0.0 else 1)
	for i in total + 1:
		var a := TAU * i / total + giro + PI / 2.0
		var k := r2 if r2 > 0.0 and i % 2 == 1 else r
		out.append(Vector3(cos(a) * k, sin(a) * k, 0.0))
	return out

static func poli(lados: int, ancho := 0.09, r2 := 0.0, giro := 0.0) -> Mesh:
	return cinta("poli%d_%.2f_%.2f_%.2f" % [lados, ancho, r2, giro], anillo(lados, 1.0, r2, giro), ancho)

## Línea quebrada de (0,0,0) a (0,0,-1).
static func quebrada(semilla: int, amp: float, tramos: int) -> PackedVector3Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var out := PackedVector3Array([Vector3.ZERO])
	for i in range(1, tramos):
		out.append(Vector3(rng.randf_range(-amp, amp), rng.randf_range(-amp, amp), -float(i) / tramos))
	out.append(Vector3(0, 0, -1))
	return out

static func curva(n: int, f: Callable) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in n + 1:
		out.append(f.call(float(i) / n))
	return out

static func mirar(d: Vector3) -> Basis:
	if d.length_squared() < 0.0001:
		return Basis.IDENTITY
	var n := d.normalized()
	return Basis.looking_at(n, Vector3.RIGHT if absf(n.y) > 0.98 else Vector3.UP)

## Base tumbada sobre el piso (la malla XY queda mirando arriba).
static func plano(r: float, giro := 0.0) -> Basis:
	return Basis(Vector3.UP, giro) * Basis(Vector3.RIGHT, -PI / 2.0) * Basis.from_scale(Vector3(r, r, r))

## Transformación con posición, tamaño y giro.
static func t(pos := Vector3.ZERO, escala := 1.0, giro := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(giro) * Basis.from_scale(Vector3.ONE * escala), pos)

# ---------------- materia ----------------

static func huella(i: int) -> String:
	return "arc_%s|%s|%s" % HUELLAS[i]

static func materiales() -> Array[Material]:
	var out: Array[Material] = [VfxLib.mat("crystal")]
	for k: String in M:
		out.append(VfxLib.mat(M[k]))
	return out

static func _color(spec: SpellSpec) -> Color:
	return VfxLib.pal(spec.element)[1]

static func _mat(i: int) -> ShaderMaterial:
	var m: String = HUELLAS[i][2]
	return VfxLib.mat("crystal") if m == "cristal" else VfxLib.mat(M[m])

## Pieza con la materia de la técnica ya teñida.
static func _p(parent: Node3D, i: int, spec: SpellSpec, mesh: Mesh, xf := Transform3D.IDENTITY, materia := "") -> MeshInstance3D:
	var m := materia if materia != "" else String(HUELLAS[i][2])
	if m == "cristal":
		var c := Firma.pieza(parent, mesh, VfxLib.mat("crystal"), xf)
		VfxLib.paint(c, spec.element)
		return c
	return Firma.pieza(parent, mesh, VfxLib.mat(M[m]), xf, {&"col": _color(spec)})

## Malla característica de la técnica, de tamaño ~1.
static func _firma(i: int) -> Mesh:
	match i:
		0: return poli(4, 0.3, 0.25)
		1: return cinta("horquilla", quebrada(3, 0.3, 7), 0.12, true)
		2: return poli(6, 0.16)
		3: return VfxLib.mesh(&"shard")
		4: return poli(5, 0.14, 0.4)
		5: return poli(3, 0.07)
		6: return cintas("trenza", func() -> Array: return [
			curva(20, func(u: float) -> Vector3: return Vector3(sin(u * TAU * 2.0) * 0.18, cos(u * TAU * 2.0) * 0.18, -u)),
			curva(20, func(u: float) -> Vector3: return Vector3(-sin(u * TAU * 2.0) * 0.18, -cos(u * TAU * 2.0) * 0.18, -u))], 0.1, true)
		7: return VfxLib.mesh(&"shard_b")
		8: return cintas("filamentos", func() -> Array: return [quebrada(8, 0.16, 12), quebrada(9, 0.16, 12)], 0.09, true)
		9: return cintas("icopuas", func() -> Array:
			var out: Array = []
			var f := (1.0 + sqrt(5.0)) / 2.0
			for a: float in [-1.0, 1.0]:
				for b: float in [-f, f]:
					for v: Vector3 in [Vector3(0, a, b), Vector3(a, b, 0), Vector3(b, 0, a)]:
						out.append(PackedVector3Array([v.normalized() * 0.55, v.normalized()]))
			return out, 0.11, true)
		10: return VfxLib.mesh(&"shard")
		11: return cinta("arco", curva(14, func(u: float) -> Vector3:
			return Vector3(0.05 if int(u * 14.0) % 2 == 1 else -0.05, sin(u * PI) * 0.28, -u)), 0.1, true)
		12: return cinta("cortina", curva(10, func(u: float) -> Vector3: return Vector3(sin(u * 9.0) * 0.14, u * 2.0 - 1.0, 0)), 0.55)
		13: return VfxLib.mesh(&"tongue")
		14: return VfxLib.mesh(&"sphere")
		15: return cintas("dardo", func() -> Array: return [
			PackedVector3Array([Vector3(0, 0, -1), Vector3(0.35, 0, 0), Vector3(0, 0, 0.45), Vector3(-0.35, 0, 0), Vector3(0, 0, -1)]),
			PackedVector3Array([Vector3(0, 0, -1), Vector3(0, 0.35, 0), Vector3(0, 0, 0.45), Vector3(0, -0.35, 0), Vector3(0, 0, -1)])], 0.11, true)
		16: return cinta("helice", curva(60, func(u: float) -> Vector3:
			return Vector3(cos(u * TAU * 5.0) * 0.28, sin(u * TAU * 5.0) * 0.28, -u)), 0.09, true)
		17: return VfxLib.mesh(&"tongue")
		18: return cinta("recta", curva(6, func(u: float) -> Vector3: return Vector3(0, 0, -u)), 0.14, true)
		19: return VfxLib.mesh(&"shard_b")
		20: return cinta("medialuna", curva(16, func(u: float) -> Vector3:
			var a := u * PI * 1.1
			return Vector3(cos(a), sin(a), 0)), 0.3, false, 0.95)
		21: return poli(8, 0.28)
		22: return poli(3, 0.14)
		23: return poli(4, 0.45, 0.2, PI / 4.0)
		24: return cinta("columna", curva(9, func(u: float) -> Vector3:
			return Vector3(0.0 if u <= 0.0 else sin(u * 47.0) * 0.14, 1.0 - u, 0.0 if u >= 1.0 else cos(u * 31.0) * 0.14)), 0.09, true)
		25: return VfxLib.mesh(&"shard")
		26: return poli(6, 0.07, 0.0, PI / 6.0)
		27: return cintas("constelacion", func() -> Array:
			var out: Array = []
			var v: Array[Vector3] = []
			for k in 14:
				var a := k * 2.399
				var h := 0.25 + 0.7 * fposmod(k * 0.618, 1.0)
				v.append(Vector3(cos(a) * sqrt(1.0 - h * h), h, sin(a) * sqrt(1.0 - h * h)))
			for k in 14:
				out.append(PackedVector3Array([v[k], v[(k + 3) % 14]]))
				for e: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
					out.append(PackedVector3Array([v[k] - e * 0.05, v[k] + e * 0.05]))
			return out, 0.015, true)
		28: return cinta("aro_fino", anillo(24), 0.06)
		_: return VfxLib.mesh(&"sphere")

# ---------------- gesto, carga, salida ----------------

static func gesto(i: int, _spec: SpellSpec) -> Dictionary:
	var g: Array = GESTOS[i % 5]
	# Cada técnica corre un poco la postura y la muñeca: ninguna prepara igual que otra.
	var k := floorf(i / 5.0)
	var mover := Vector3(sin(i * 2.1) * 0.05, cos(i * 1.7) * 0.06, sin(i * 0.9) * 0.04)
	var torcer := Vector3((k - 2.5) * 9.0, sin(i * 1.3) * 22.0, (k - 2.5) * 14.0)
	var lado: String = g[0]
	if i % 5 == 0 and k >= 3.0:
		lado = "l"
	var remate: Vector3 = g[3]
	remate += mover * 0.5
	var giro: Vector3 = g[4]
	giro += torcer * 0.4
	var prep: Vector3 = g[1]
	var rot: Vector3 = g[2]
	return Firma.armar_gesto(lado, [prep + mover, rot + torcer], [remate, giro],
		[remate + Vector3(0, -0.04, 0.06), giro * 0.75], Vector3(0.0, g[5], 0.0),
		[&"abierta", &"varita", &"apunta"][i % 3])

## La materia de la técnica se junta en la mano: cada una con su forma y su manera de moverse.
static func carga(i: int, spec: SpellSpec, ancla: Node3D) -> VfxNode:
	var n := Firma.nodo(spec, 0.12)
	ancla.add_child(n)
	var cant := 1 + (i * 3) % 4
	var mesh := _firma(i)
	var piezas: Array[MeshInstance3D] = []
	for k in cant:
		piezas.append(_p(n, i, spec, mesh, t(Vector3.ZERO, 0.01)))
	var modo := 1 if i == 10 else i % 7
	var vel := 2.0 + (i % 5) * 1.3
	n.tracks.append(func(age: float, _d: float) -> void:
		var c := Firma.carga_de(n)
		var crece := clampf(age / 0.18, 0.0, 1.0)
		var s := (0.03 + 0.045 * c) * crece
		for k in piezas.size():
			var a := TAU * k / piezas.size() + age * vel
			var pos := Vector3.ZERO
			var giro := Vector3(0, 0, a)
			match modo:
				0: # se cierra en espiral sobre la mano
					var r := 0.16 * (1.0 - 0.7 * fposmod(age * 0.9 + k * 0.3, 1.0))
					pos = Vector3(cos(a) * r, sin(a) * r, 0)
				1: # sube por el arma
					pos = Vector3(cos(a) * 0.04, fposmod(age * 0.5 + float(k) / piezas.size(), 1.0) * 0.45 - 0.2, sin(a) * 0.04)
					giro = Vector3(PI / 2.0, a, 0)
				2: # giroscopio
					giro = Vector3(a * (1.0 if k % 2 == 0 else -0.7), a * 0.6 + k, k)
				3: # late
					s *= 1.0 + 0.45 * sin(age * 11.0 + k * 2.0)
					pos = Vector3(0, 0.05 * (k - 1), 0)
					giro = Vector3(0, a, 0)
				4: # llega desde afuera
					var r := 0.22 * (1.0 - fposmod(age * 1.4 + k * 0.25, 1.0))
					pos = Vector3(cos(k * 2.4), sin(k * 2.4), sin(k * 1.1)) * r
					giro = Vector3(k, a, 0)
				5: # corona plana que rueda
					pos = Vector3(cos(a), 0, sin(a)) * (0.07 + 0.02 * c)
					giro = Vector3(a, -a, 0)
				_: # tiembla
					pos = Vector3(sin(age * 53.0 + k), sin(age * 61.0 + k * 2), sin(age * 47.0)) * 0.012 * (0.4 + c)
					giro = Vector3(0, 0, k * PI / piezas.size() + floorf(age * 9.0) * 0.7)
			piezas[k].transform = Transform3D(Basis.from_euler(giro) * Basis.from_scale(Vector3.ONE * maxf(s, 0.001)), pos))
	n.glow(_color(spec), 0.5, 1.6)
	return n

static func salida(i: int, spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	var n := Firma.nuevo(spec, desde + dir * 0.7, 0.22, 0.14)
	n.global_basis = mirar(dir)
	var a := _p(n, i, spec, _firma(i), t(Vector3.ZERO, 0.02))
	var b := _p(n, i, spec, poli(3 + i % 6, 0.05), t(Vector3.ZERO, 0.02))
	var sentido := 1.0 if i % 2 == 0 else -1.0
	n.tracks.append(func(age: float, _d: float) -> void:
		var u := age / 0.22
		a.transform = t(Vector3(0, -0.04, -u * 0.4), 0.05 + 0.12 * u, Vector3(0, 0, age * 14.0 * sentido))
		b.transform = t(Vector3.ZERO, 0.06 + 0.26 * u, Vector3(0, 0, -age * 8.0 * sentido)))
	return n

# ---------------- proyectiles ----------------

static func proyectil(i: int, spec: SpellSpec) -> VfxNode:
	if spec.form != &"proyectil":
		return null
	var n := Firma.nodo(spec, 0.15)
	var cuerpo := Node3D.new()
	n.add_child(cuerpo)
	var r := 0.17 + 0.015 * spec.tier
	match i:
		0: # chispa: estrella de cuatro puntas que culebrea y deja una lengua de fuego
			var e := _p(cuerpo, i, spec, _firma(i), t(Vector3.ZERO, r * 1.3), "trazo")
			var cola := _p(cuerpo, i, spec, VfxLib.mesh(&"tongue"), Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(r * 0.7, r * 5.0, r * 0.7)), Vector3.ZERO))
			n.tracks.append(func(age: float, _d: float) -> void:
				cuerpo.position = Vector3(sin(age * 31.0), sin(age * 23.0), 0) * r * 0.7
				e.transform = t(Vector3.ZERO, r * (1.2 + 0.3 * sin(age * 40.0)), Vector3(0, 0, age * 19.0))
				cola.rotation.y = age * 9.0)
		5: # orbe de fuerza: tres triángulos como giróscopo
			var aros: Array[MeshInstance3D] = []
			for k in 3:
				aros.append(_p(cuerpo, i, spec, _firma(i), t(Vector3.ZERO, r * 1.5)))
				_p(aros[k], i, spec, _firma(i), t(Vector3.ZERO, 1.0, Vector3(0, 0, PI)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var eje := Vector3(k == 0, k == 1, k == 2)
					aros[k].transform = Transform3D(Basis(eje, age * (7.0 + k * 2.0)) * Basis(Vector3(eje.y, eje.z, eje.x), k * 1.1) * Basis.from_scale(Vector3.ONE * r * 1.5), Vector3.ZERO))
		10: # cometa: cabeza de cristal y cola de cristales en hélice
			var cabeza := _p(cuerpo, i, spec, _firma(i), Transform3D(Basis(Vector3.RIGHT, -PI / 2.0) * Basis.from_scale(Vector3(r, r * 2.6, r)), Vector3(0, 0, r)))
			var cola: Array[MeshInstance3D] = []
			for k in 6:
				cola.append(_p(cuerpo, i, spec, VfxLib.mesh(&"shard_b"), t(Vector3.ZERO, r * 0.3)))
			n.tracks.append(func(age: float, _d: float) -> void:
				cabeza.rotate_object_local(Vector3.UP, 0.05)
				var largo := clampf(age / 0.2, 0.05, 1.0)
				for k in 6:
					var a := age * 8.0 - k * 1.05
					cola[k].transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(1, 3, 1) * r * 0.45 * (1.0 - k / 7.0)),
						Vector3(cos(a) * r * 0.9, sin(a) * r * 0.9, r * (1.5 + k * 1.1) * largo)))
		15: # misil arcano: dardo de trazos que gira en tonel con sus ecos
			var dardos: Array[MeshInstance3D] = []
			for k in 3:
				dardos.append(_p(cuerpo, i, spec, _firma(i), t(Vector3(0, 0, k * r * 2.2), r * 1.7 * (1.0 - k * 0.27))))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					dardos[k].rotation.z = age * 13.0 - k * 0.7)
		20: # esfera oscura: bola de vacío con dos medialunas que giran a contramano
			_p(cuerpo, i, spec, VfxLib.mesh(&"sphere"), t(Vector3.ZERO, r * 1.1))
			var a := _p(cuerpo, i, spec, _firma(i), t(Vector3.ZERO, r * 2.1))
			var b := _p(cuerpo, i, spec, _firma(i), t(Vector3.ZERO, r * 1.6))
			n.tracks.append(func(age: float, _d: float) -> void:
				a.transform = t(Vector3.ZERO, r * 2.1, Vector3(0.5, 0, age * 6.0))
				b.transform = t(Vector3.ZERO, r * 1.6, Vector3(-0.5, 0, -age * 9.0)))
		25: # fragmentación: racimo de esquirlas que se abre y se junta
			var esq: Array[MeshInstance3D] = []
			for k in 5:
				esq.append(_p(cuerpo, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var abre := r * (0.5 + 0.8 * absf(sin(age * 9.0)))
				for k in 5:
					var a := TAU * k / 5.0 + age * 2.0
					var d := Vector3(cos(a), sin(a), 0.4 * sin(a * 2.0))
					esq[k].transform = Transform3D(VfxElements.aim(d + Vector3(0, 0, -0.8)) * Basis.from_scale(Vector3(r * 0.35, r * 1.5, r * 0.35)), d * abre))
		_:
			n.free()
			return null
	_rango(cuerpo, spec, r * 1.8)
	n.glow(_color(spec), 1.4, 3.0)
	return n

## Maestría: rombos que giran (uno por rango). Especialización: un polígono fino con sus lados.
static func _rango(parent: Node3D, spec: SpellSpec, r: float) -> void:
	if spec.mastery <= 0:
		return
	var giro := Node3D.new()
	parent.add_child(giro)
	for k in spec.mastery:
		var a := TAU * k / spec.mastery
		Firma.pieza(giro, poli(4, 0.5), VfxLib.mat(M.trazo), t(Vector3(cos(a), sin(a), 0) * r, r * 0.13), {&"col": _color(spec).lightened(0.4)})
	if spec.path != "":
		Firma.pieza(giro, poli(3 + absi(hash(spec.path)) % 5, 0.04), VfxLib.mat(M.trazo), t(Vector3.ZERO, r * 1.15), {&"col": _color(spec)})
	var n := parent
	while n and not n is VfxNode:
		n = n.get_parent()
	(n as VfxNode).tracks.append(func(age: float, _d: float) -> void:
		giro.rotation.z = age * 2.4)

# ---------------- rayos y haces ----------------

static func rayo(i: int, spec: SpellSpec, desde: Vector3, hasta: Vector3) -> VfxNode:
	if spec.form != &"rayo":
		return null
	var n := Firma.nuevo(spec, desde, 0.45, 0.18)
	var largo := maxf(desde.distance_to(hasta), 0.1)
	var base := mirar(hasta - desde)
	n.global_basis = base
	var w := 0.3 + 0.04 * spec.tier
	match i:
		1: # relámpago: tronco quebrado con dos horquillas, parpadea
			var tronco := _p(n, i, spec, _firma(i), Transform3D(Basis.from_scale(Vector3(w * 2.0, w * 2.0, largo)), Vector3.ZERO))
			for k in 2:
				var desde_z := -largo * (0.35 + 0.28 * k)
				_p(n, i, spec, cinta("rama", quebrada(12, 0.22, 5), 0.09, true), Transform3D(Basis(Vector3.UP, 0.6 - 1.2 * k) * Basis.from_scale(Vector3(1, 1, largo * 0.25)), Vector3(0, 0, desde_z)))
			n.tracks.append(func(age: float, _d: float) -> void:
				n.visible = int(age * 24.0) % 4 != 2
				tronco.rotation.z = floorf(age * 18.0) * 2.1)
		6: # enlace umbrío: trenza de dos hebras negras que se retuerce hacia la víctima
			var tr := _p(n, i, spec, _firma(i), Transform3D(Basis.from_scale(Vector3(w, w, largo)), Vector3.ZERO))
			n.tracks.append(func(age: float, _d: float) -> void:
				var s := w * (1.6 - 2.0 * age)
				tr.transform = Transform3D(Basis(Vector3.BACK, age * 14.0) * Basis.from_scale(Vector3(maxf(s, 0.02), maxf(s, 0.02), largo)), Vector3.ZERO))
		11: # arco voltaico: comba alta con nodos cuadrados que saltan de a uno
			var alto := minf(largo * 0.5, 2.6)
			_p(n, i, spec, _firma(i), Transform3D(Basis.from_scale(Vector3(1.0, alto, largo)), Vector3.ZERO))
			var nodos: Array[MeshInstance3D] = []
			for k in 5:
				var u := (k + 1) / 6.0
				nodos.append(_p(n, i, spec, poli(4, 0.3), t(Vector3(0, sin(u * PI) * 0.28 * alto, -u * largo), 0.14)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 5:
					nodos[k].scale = Vector3.ONE * (0.34 if int(age * 22.0) % 5 == k else 0.11))
		16: # espiral: hélice que se atornilla hacia adelante
			var h := _p(n, i, spec, _firma(i), Transform3D(Basis.from_scale(Vector3(w * 1.6, w * 1.6, largo)), Vector3.ZERO))
			n.tracks.append(func(age: float, _d: float) -> void:
				h.transform = Transform3D(Basis(Vector3.BACK, -age * 22.0) * Basis.from_scale(Vector3(w * 1.6, w * 1.6, largo)), Vector3.ZERO)
				h.set_instance_shader_parameter(&"grow", clampf(age / 0.1, 0.0, 1.0)))
		21: # cadena de escarcha: eslabones de cristal que aparecen en orden, cruzados
			var paso := 0.34
			var cuantos := clampi(int(largo / paso), 2, 26)
			var eslabones: Array[MeshInstance3D] = []
			for k in cuantos:
				var b := Basis(Vector3.BACK, PI / 2.0 * (k % 2)) * Basis(Vector3.UP, PI / 2.0) * Basis.from_scale(Vector3(largo / cuantos * 0.75, 0.13, 0.13))
				eslabones.append(_p(n, i, spec, _firma(i), Transform3D(b, Vector3(0, 0, -largo * (k + 0.5) / cuantos))))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in eslabones.size():
					eslabones[k].visible = age >= 0.1 * k / eslabones.size())
		26: # resonancia: hexágonos en fila que laten como una onda de sonido
			var cuantos := clampi(int(largo / 1.2), 3, 14)
			var aros: Array[MeshInstance3D] = []
			for k in cuantos:
				aros.append(_p(n, i, spec, _firma(i), t(Vector3(0, 0, -largo * (k + 0.6) / cuantos), w)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in aros.size():
					var onda := maxf(0.0, 1.0 - absf(age * 34.0 - k) * 0.35)
					aros[k].scale = Vector3.ONE * w * (0.5 + 1.4 * onda))
		_:
			# Los sostenidos también se dibujan acá si alguien los pide como destello.
			var nodo := haz(i, spec)
			if nodo == null:
				n.queue_free()
				return null
			n.global_basis = Basis.IDENTITY
			n.add_child(nodo)
			(nodo.get_meta(&"extremos") as Callable).call(desde, hasta)
	_rango(n, spec, 0.35)
	n.glow(_color(spec), 1.8, 4.0, Vector3(0, 0, -largo * 0.5), 0.45)
	return n

## Canalizados: nodo persistente; "extremos" lo estira entre la mano y el final real del haz.
static func haz(i: int, spec: SpellSpec) -> VfxNode:
	if spec.form != &"rayo" or i % 5 != 3:
		return null
	var n := Firma.nodo(spec, 0.12)
	var eje := Node3D.new()
	n.add_child(eje)
	var piezas: Array[MeshInstance3D] = []
	var largo := [1.0]
	var w := 0.22 + 0.03 * spec.tier
	match i:
		3: # lanza de hielo: astas de cristal que brotan una tras otra, con punta
			for k in 14:
				piezas.append(_p(eje, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var l: float = largo[0]
				var llega := clampf(age / 0.2, 0.05, 1.0)
				for k in 14:
					var u := k / 14.0
					var punta := k == 13
					var alto := l / 12.0 * (1.5 if punta else 1.0)
					var lado := Vector3.ZERO if punta else Vector3(cos(k * 2.4), sin(k * 2.4), 0) * 0.07
					piezas[k].visible = u < llega
					piezas[k].transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0) * Basis.from_scale(Vector3(w * (0.7 if punta else 0.3), alto, w * (0.7 if punta else 0.3))),
						lado + Vector3(0, 0, -u * l)))
		8: # haz de plasma: dos filamentos quebrados y cuentas que corren
			piezas.append(_p(eje, i, spec, _firma(i)))
			for k in 6:
				piezas.append(_p(eje, i, spec, poli(4, 0.9), t(Vector3.ZERO, w * 0.3)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var l: float = largo[0]
				piezas[0].transform = Transform3D(Basis(Vector3.BACK, floorf(age * 16.0) * 1.9) * Basis.from_scale(Vector3(w * 2.0, w * 2.0, l)), Vector3.ZERO)
				for k in 6:
					piezas[k + 1].transform = t(Vector3(0, 0, -fposmod(age * 2.6 + k / 6.0, 1.0) * l), w * 0.45, Vector3(0, 0, age * 9.0)))
		13: # aliento solar: lenguas de fuego que salen de la mano y se abren
			for k in 16:
				piezas.append(_p(eje, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var l: float = largo[0]
				for k in 16:
					var u := fposmod(age * 1.9 + k / 16.0, 1.0)
					var a := k * 2.399
					var abre := u * minf(l * 0.14, 0.9)
					var d := Vector3(cos(a) * abre, sin(a) * abre, -u * l)
					piezas[k].transform = Transform3D(VfxElements.aim(Vector3(cos(a) * 0.14, sin(a) * 0.14, -1.0)) * Basis.from_scale(Vector3(0.09 + u * 0.3, 0.3 + u * 1.0, 0.09 + u * 0.3)), d))
		18: # desintegración: un filo recto y cubos que se desprenden del final
			piezas.append(_p(eje, i, spec, _firma(i)))
			for k in 12:
				piezas.append(_p(eje, i, spec, poli(4, 0.5, 0.0, PI / 4.0)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var l: float = largo[0]
				piezas[0].transform = Transform3D(Basis.from_scale(Vector3(w * (1.0 + 0.3 * sin(age * 40.0)), w, l)), Vector3.ZERO)
				for k in 12:
					var u := fposmod(age * 1.5 + k / 12.0, 1.0)
					var a := k * 2.399
					piezas[k + 1].transform = t(Vector3(cos(a) * u * 0.8, sin(a) * u * 0.8 + u * 0.4, -l + u * 0.5), 0.13 * (1.0 - u) + 0.01, Vector3(a, k, age)))
		23: # río de estrellas: estrellas que corren por un cauce ondulado
			for k in 30:
				piezas.append(_p(eje, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var l: float = largo[0]
				for k in 30:
					var u := fposmod(age * 1.2 + k / 30.0, 1.0)
					var ancho := sin(u * PI)
					piezas[k].transform = t(Vector3(sin(u * 14.0 - age * 5.0) * 0.45 * ancho + cos(k * 5.0) * 0.16, sin(k * 7.0) * 0.14 + cos(u * 9.0) * 0.1, -u * l),
						0.06 + 0.05 * absf(sin(age * 8.0 + k)), Vector3(0, 0, age * 4.0 + k)))
		28: # vacío absoluto: tubo negro con aros que se tragan hacia el centro
			var tubo := _p(eje, i, spec, Firma.malla("g_tubo", func() -> Mesh:
				var c := CylinderMesh.new()
				c.top_radius = 1.0
				c.bottom_radius = 1.0
				c.height = 1.0
				c.radial_segments = 12
				c.cap_top = false
				c.cap_bottom = false
				return c))
			for k in 10:
				piezas.append(_p(eje, i, spec, _firma(i)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var l: float = largo[0]
				tubo.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0) * Basis.from_scale(Vector3(w * 0.55, l, w * 0.55)), Vector3(0, 0, -l * 0.5))
				for k in 10:
					var u := fposmod(k / 10.0 - age * 0.35, 1.0)
					piezas[k].transform = t(Vector3(0, 0, -u * l), w * (2.6 - 2.0 * fposmod(age * 2.0 + k * 0.3, 1.0))))
	_rango(eje, spec, 0.4)
	n.set_meta(&"extremos", func(desde: Vector3, hasta: Vector3) -> void:
		if not eje.is_inside_tree():
			return
		largo[0] = maxf(desde.distance_to(hasta), 0.1)
		eje.global_transform = Transform3D(mirar(hasta - desde), desde))
	return n

# ---------------- impactos ----------------

## Golpe sobre algo. Los que además estallan (nova) no pasan por acá.
static func impacto(i: int, spec: SpellSpec, pos: Vector3, normal: Vector3) -> VfxNode:
	var n := Firma.nuevo(spec, pos, 0.75, 0.3)
	var cara := mirar(normal if normal.length_squared() > 0.001 else Vector3.UP)
	n.global_basis = cara
	var cant := 3 + (i * 5) % 6
	var mesh := _firma(i) if not i in [1, 6, 8, 11, 16, 18] else _marca(i)
	var piezas: Array[MeshInstance3D] = []
	for k in cant:
		piezas.append(_p(n, i, spec, mesh, t(Vector3.ZERO, 0.02)))
	var modo := int(i / 5) % 6
	var fila := i % 5
	n.tracks.append(func(age: float, _d: float) -> void:
		var u := 1.0 - pow(1.0 - clampf(age / 0.3, 0.0, 1.0), 2.0)
		for k in piezas.size():
			var a := TAU * k / piezas.size() + fila * 0.4
			var radial := Vector3(cos(a), sin(a), 0)
			var pos_k := Vector3.ZERO
			var base := Basis(Vector3.BACK, a)
			var s := 0.16
			match modo:
				0: # salpica hacia afuera
					pos_k = radial * u * 0.7 + Vector3(0, -age * age * 1.5, -u * 0.25)
					s = 0.17 * (1.0 - age)
				1: # crece clavado alrededor del punto
					pos_k = radial * 0.18
					base = VfxElements.aim(radial * 0.8 + Vector3(0, 0, -1.0))
					s = 0.42 * u
				2: # aros concéntricos que se abren
					s = (0.12 + 0.13 * k) * (0.3 + u)
					base = Basis(Vector3.BACK, a + age * (3.0 if k % 2 == 0 else -3.0))
				3: # pétalos que se cierran sobre la víctima
					pos_k = radial * (0.75 * (1.0 - u) + 0.08)
					base = Basis(Vector3.BACK, a - PI / 2.0)
					s = 0.24
				4: # chorro a lo largo de la normal
					pos_k = Vector3(cos(a) * 0.12, sin(a) * 0.12, -u * (0.2 + 0.13 * k))
					base = VfxElements.aim(Vector3(cos(a) * 0.3, sin(a) * 0.3, -1.0))
					s = 0.3 * (1.0 - 0.5 * age)
				_: # molinete
					pos_k = Vector3(cos(a + age * 9.0), sin(a + age * 9.0), 0) * u * 0.5
					base = Basis(Vector3.BACK, a + age * 14.0)
					s = 0.2
			piezas[k].transform = Transform3D(base * Basis.from_scale(Vector3.ONE * maxf(s, 0.001)), pos_k))
	_rango(n, spec, 0.55)
	n.glow(_color(spec), 1.6, 3.0, Vector3.ZERO, 0.3)
	if normal.y > 0.7:
		_resto(i, spec, pos, 0.55)
	return n

## Marca plana para los rayos (la malla del rayo es un largo, no sirve de salpicadura).
static func _marca(i: int) -> Mesh:
	match i:
		1: return cinta("chispa_rota", quebrada(21, 0.35, 4), 0.2)
		6: return poli(3, 0.3, 0.3)
		8: return poli(8, 0.2, 0.45)
		11: return poli(4, 0.25)
		16: return cinta("espiral_plana", curva(30, func(u: float) -> Vector3:
			return Vector3(cos(u * TAU * 2.0), sin(u * TAU * 2.0), 0) * u), 0.12)
		_: return poli(4, 0.6, 0.0, PI / 4.0)

## Lo que queda dibujado en el piso, con la materia de la técnica (no hay nada si no hay piso cerca).
static func _resto(i: int, spec: SpellSpec, pos: Vector3, r: float) -> void:
	var y := SpellVfx.floor_y(pos, 2.5)
	if is_nan(y):
		return
	var n := Firma.nuevo(spec, Vector3(pos.x, y + 0.03, pos.z), 2.6, 1.4)
	var mesh: Mesh = [poli(4, 0.07, 0.3), poli(6, 0.05), poli(12, 0.04, 0.72), poli(3, 0.06, 0.45), poli(9, 0.05, 0.6)][i % 5]
	_p(n, i, spec, mesh, Transform3D(plano(r, i * 0.53), Vector3.ZERO), "vacio" if spec.element == &"oscuridad" else "trazo")
	if spec.element == &"hielo":
		for k in 6:
			var a := TAU * k / 6.0
			_p(n, i, spec, VfxLib.mesh(&"shard_b"), Transform3D(VfxElements.aim(Vector3(cos(a), 1.6, sin(a))) * Basis.from_scale(Vector3(0.05, 0.22, 0.05)), Vector3(cos(a), 0, sin(a)) * r * 0.6), "cristal")
	elif spec.element == &"fuego":
		VfxParticles.add(n, &"embers", &"fuego", 0.7, r * 0.6, 0.5, true)

# ---------------- cataclismos ----------------

static func estallido(i: int, spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	if spec.form != &"area":
		return null
	var suelo := Firma.piso(pos)
	var n := Firma.nuevo(spec, suelo, 1.4, 0.5)
	match i:
		4: # estrella caída: la estela llega de arriba y quema una estrella de cinco puntas
			var estela := _p(n, i, spec, VfxLib.mesh(&"tongue"))
			var marca := _p(n, i, spec, _firma(i), Transform3D(plano(radio), Vector3(0, 0.05, 0)))
			var puntas: Array[MeshInstance3D] = []
			for k in 5:
				var a := TAU * k / 5.0
				puntas.append(_p(n, i, spec, VfxLib.mesh(&"tongue"), t(Vector3(cos(a), 0, -sin(a)) * radio * 0.7, 0.01)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var cae := clampf(age / 0.1, 0.0, 1.0)
				estela.transform = Transform3D(Basis.from_scale(Vector3(radio * 0.14, 6.0 * (1.0 - cae) + 1.6 * maxf(0.0, 1.0 - age), radio * 0.14)), Vector3(0, 7.0 * (1.0 - cae), 0))
				marca.set_instance_shader_parameter(&"grow", cae)
				for k in 5:
					var h := radio * 0.55 * maxf(0.01, sin(clampf(age / 0.9, 0.0, 1.0) * PI))
					puntas[k].scale = Vector3(radio * 0.1, h, radio * 0.1))
		9: # estallido astral: icosaedro de púas que se infla hasta el radio
			var a := _p(n, i, spec, _firma(i), t(Vector3(0, 1, 0), 0.1))
			var b := _p(n, i, spec, _firma(i), t(Vector3(0, 1, 0), 0.1))
			var onda := _p(n, i, spec, poli(5, 0.05), Transform3D(plano(0.1), Vector3(0, 0.08, 0)))
			n.tracks.append(func(age: float, _d: float) -> void:
				var u := 1.0 - pow(1.0 - clampf(age / 0.3, 0.0, 1.0), 3.0)
				a.transform = t(Vector3(0, 1, 0), radio * u, Vector3(age * 1.7, age * 2.3, 0))
				b.transform = t(Vector3(0, 1, 0), radio * u * 0.55, Vector3(-age * 3.0, 0, age * 2.0))
				onda.transform = Transform3D(plano(maxf(radio * u, 0.1), age), Vector3(0, 0.08, 0)))
		14: # silencio del vacío: una cúpula negra se traga hacia el centro y queda el aro
			var cupula := _p(n, i, spec, _firma(i), t(Vector3.ZERO, radio))
			var borde := _p(n, i, spec, poli(24, 0.06), Transform3D(plano(radio), Vector3(0, 0.06, 0)))
			var hilos: Array[MeshInstance3D] = []
			for k in 10:
				hilos.append(_p(n, i, spec, cinta("radio", curva(3, func(u: float) -> Vector3: return Vector3(u, 0, 0)), 0.04, true), t(Vector3(0, 0.1, 0), radio, Vector3(0, TAU * k / 10.0, 0))))
			n.tracks.append(func(age: float, _d: float) -> void:
				var u := clampf(age / 0.55, 0.0, 1.0)
				cupula.scale = Vector3(1, 0.55, 1) * radio * maxf(0.02, 1.0 - u * u)
				borde.set_instance_shader_parameter(&"grow", clampf(age / 0.1, 0.0, 1.0))
				for k in hilos.size():
					hilos[k].scale = Vector3.ONE * radio * maxf(0.02, 1.0 - u))
		19: # invierno eterno: tres hileras de cristales que crecen del centro al borde
			for fila in 3:
				var rr := radio * (0.35 + 0.31 * fila)
				var cuantos := 6 + fila * 5
				for k in cuantos:
					var a := TAU * (k + fila * 0.5) / cuantos
					var d := Vector3(cos(a), 0, sin(a))
					var c := _p(n, i, spec, _firma(i), Transform3D(VfxElements.aim(d * 0.5 + Vector3.UP) * Basis.from_scale(Vector3(0.13 + 0.05 * fila, 0.5 + 0.35 * fila, 0.13 + 0.05 * fila)), d * rr))
					VfxElements.extrude(n, c, fila * 0.09, 0.2)
			_p(n, i, spec, poli(6, 0.05), Transform3D(plano(radio), Vector3(0, 0.05, 0)), "trazo")
		24: # tempestad: columnas de rayo caen de un aro nuboso en puntos distintos
			var nube := _p(n, i, spec, poli(12, 0.12, 0.8), Transform3D(plano(radio), Vector3(0, 4.0, 0)), "vacio")
			var col: Array[MeshInstance3D] = []
			for k in 8:
				var a := k * 2.399
				var rr := radio * sqrt((k + 0.5) / 8.0)
				col.append(_p(n, i, spec, _firma(i), Transform3D(Basis.from_scale(Vector3(1, 4.0, 1)), Vector3(cos(a) * rr, 0, sin(a) * rr))))
				_p(n, i, spec, poli(5, 0.18, 0.4), Transform3D(plano(0.4, a), Vector3(cos(a) * rr, 0.06, sin(a) * rr)), "trazo")
			n.tracks.append(func(age: float, _d: float) -> void:
				nube.transform = Transform3D(plano(radio, age * 1.5), Vector3(0, 4.0, 0))
				for k in col.size():
					col[k].visible = k == 0 and age < 0.15 or (int(age * 20.0) + k * 3) % 5 < 2)
		29: # supernova: tres cáscaras de fuego, una detrás de otra, y rayos planos de estrella
			var capas: Array[MeshInstance3D] = []
			for k in 3:
				capas.append(_p(n, i, spec, _firma(i), t(Vector3(0, 0.6, 0), 0.05)))
			var sol := _p(n, i, spec, poli(14, 0.08, 0.3), Transform3D(plano(0.1), Vector3(0, 0.1, 0)), "trazo")
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					var u := clampf((age - k * 0.12) / 0.35, 0.0, 1.0)
					capas[k].visible = u > 0.0 and u < 1.0
					capas[k].transform = t(Vector3(0, 0.6, 0), maxf(0.05, radio * (1.0 - pow(1.0 - u, 3.0)) * (1.0 - 0.2 * k)), Vector3(k, age * 2.0, 0))
				sol.transform = Transform3D(plano(maxf(0.1, radio * clampf(age / 0.2, 0.0, 1.0))), Vector3(0, 0.1, 0)))
			VfxParticles.add(n, &"embers", &"fuego", 1.2, radio * 0.5, 1.2, true, Vector3(0, 0.6, 0))
		_:
			n.queue_free()
			return null
	_rango(n, spec, radio * 0.5)
	n.glow(_color(spec), 3.0, radio * 1.6 + 1.0, Vector3(0, 1.2, 0), 0.8)
	_resto(i, spec, suelo + Vector3.UP * 0.5, radio)
	VfxLib.shake(0.3, 0.25)
	return n

## El cuerpo del cataclismo va en estallido; llegan juntos.
static func pulso(i: int, spec: SpellSpec, pos: Vector3, _radio: float) -> VfxNode:
	return Firma.nada(spec, pos) if i % 5 == 4 else null

static func zona(_i: int, _spec: SpellSpec) -> VfxNode:
	return null

# ---------------- barreras ----------------

static func escudo(i: int, spec: SpellSpec) -> VfxNode:
	if spec.form != &"escudo":
		return null
	var n := Firma.nodo(spec)
	var r := maxf(spec.radius, 0.9)
	var piezas: Array[MeshInstance3D] = []
	match i:
		2: # égida: seis placas hexagonales en órbita
			for k in 6:
				piezas.append(_p(n, i, spec, _firma(i)))
				_p(piezas[k], i, spec, poli(6, 0.07), t(Vector3.ZERO, 0.6))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 6:
					var a := TAU * k / 6.0 + age * 1.4
					var p := Vector3(cos(a) * r, -0.15 + 0.35 * (k % 2), sin(a) * r)
					piezas[k].transform = Transform3D(Basis(Vector3.UP, PI / 2.0 - a) * Basis.from_scale(Vector3.ONE * r * 0.28 * clampf(age / 0.25, 0.0, 1.0)), p))
		7: # piel glacial: cristales que crecen desde los pies y abrazan el cuerpo
			for k in 11:
				var a := TAU * k / 11.0
				var d := Vector3(cos(a), 0, sin(a))
				var h := 0.5 + 0.45 * fposmod(k * 0.618, 1.0)
				piezas.append(_p(n, i, spec, _firma(i), Transform3D(VfxElements.aim(Vector3.UP - d * 0.22) * Basis.from_scale(Vector3(0.11, h, 0.11)), d * r * 0.8 + Vector3(0, -1.0, 0))))
				VfxElements.extrude(n, piezas[k], k * 0.025, 0.3)
		12: # velo astral: cortinas negras que ondulan alrededor
			for k in 7:
				piezas.append(_p(n, i, spec, _firma(i)))
				for j in 2:
					_p(piezas[k], i, spec, poli(4, 0.5, 0.2), t(Vector3(0.1 * j, -0.3 + 0.7 * j, 0.02), 0.07), "trazo")
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 7:
					var a := TAU * k / 7.0 + sin(age * 1.3 + k) * 0.18
					piezas[k].transform = Transform3D(Basis(Vector3.UP, PI / 2.0 - a) * Basis(Vector3.BACK, sin(age * 2.2 + k * 1.7) * 0.14)
						* Basis.from_scale(Vector3(r * 0.32, clampf(age / 0.35, 0.05, 1.0) * 0.95, r * 0.32)), Vector3(cos(a) * r, -0.05, sin(a) * r)))
		17: # corona de fuego: dientes de fuego sobre la cabeza y uno bajo que gira al revés
			for k in 14:
				piezas.append(_p(n, i, spec, _firma(i)))
			_p(n, i, spec, poli(14, 0.05), Transform3D(plano(r * 0.55), Vector3(0, 0.95, 0)), "trazo")
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 14:
					var alta := k < 9
					var a := TAU * k / (9.0 if alta else 5.0) + age * (2.2 if alta else -3.0)
					var rr := r * (0.55 if alta else 0.9)
					var h := (0.34 if alta else 0.5) * (1.0 + 0.3 * sin(age * 9.0 + k * 2.0))
					piezas[k].transform = Transform3D(Basis.from_scale(Vector3(0.09, h, 0.09)), Vector3(cos(a) * rr, 0.95 if alta else -0.95, sin(a) * rr)))
		22: # barrera de fase: marcos triangulares que aparecen y desaparecen en contrafase
			for k in 8:
				piezas.append(_p(n, i, spec, _firma(i), Transform3D(Basis(Vector3.UP, PI / 2.0 - TAU * k / 8.0) * Basis.from_scale(Vector3(r * 0.45, r * 0.7 * (1.0 if k % 2 == 0 else -1.0), r * 0.45)),
					Vector3(cos(TAU * k / 8.0) * r, 0, sin(TAU * k / 8.0) * r))))
			n.tracks.append(func(age: float, _d: float) -> void:
				n.rotation.y = floorf(age * 4.0) * 0.13
				for k in 8:
					piezas[k].set_instance_shader_parameter(&"grow", clampf(0.5 + 1.2 * sin(age * 4.0 + PI * (k % 2)), 0.0, 1.0)))
		27: # firmamento: cúpula de constelación que gira despacio
			for k in 3:
				piezas.append(_p(n, i, spec, _firma(i), t(Vector3(0, -0.7, 0), 0.05)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 3:
					piezas[k].transform = t(Vector3(0, -0.8, 0), r * 1.35 * clampf(age / 0.4, 0.05, 1.0), Vector3(0, TAU * k / 3.0 + age * 0.35, 0)))
		_:
			n.free()
			return null
	_rango(n, spec, r * 0.8)
	n.set_meta(&"fuerza", func(ratio: float) -> void:
		for k in piezas.size():
			piezas[k].visible = k < maxi(1, ceili(piezas.size() * clampf(ratio, 0.0, 1.0))))
	n.glow(_color(spec), 0.8, r * 2.0)
	return n

static func golpe_escudo(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	if spec.form != &"escudo":
		return null
	var n := Firma.nuevo(spec, pos, 0.35, 0.2)
	var camara := n.get_viewport().get_camera_3d()
	if camara and camara.global_position.distance_squared_to(pos) > 0.01:
		n.global_basis = mirar(camara.global_position - pos)
	var a := _p(n, i, spec, _firma(i), t(Vector3.ZERO, 0.1))
	var b := _p(n, i, spec, poli(3 + i % 5, 0.07), t(Vector3.ZERO, 0.1))
	n.tracks.append(func(age: float, _d: float) -> void:
		a.transform = t(Vector3.ZERO, 0.18 + age * 0.5, Vector3(0, 0, age * 8.0))
		b.transform = t(Vector3.ZERO, 0.1 + age * 1.6, Vector3(0, 0, -age * 5.0)))
	n.glow(_color(spec), 1.2, 2.5, Vector3.ZERO, 0.3)
	return n

static func rotura(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	if spec.form != &"escudo":
		return null
	var n := Firma.nuevo(spec, pos, 0.9, 0.4)
	var piezas: Array[MeshInstance3D] = []
	for k in 10:
		piezas.append(_p(n, i, spec, _firma(i), t(Vector3.ZERO, 0.15)))
	var peso := 6.0 if i in [7, 22] else (-1.5 if i == 17 else 1.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		for k in 10:
			var a := k * 2.399
			var d := Vector3(cos(a), sin(k * 1.7) * 0.6, sin(a))
			piezas[k].transform = t(d * (0.6 + age * 3.0) - Vector3(0, peso * age * age, 0), 0.22 * (1.0 - 0.6 * age), Vector3(k + age * 7.0, a, age * 5.0)))
	n.glow(_color(spec), 2.0, 4.0, Vector3.ZERO, 0.4)
	return n

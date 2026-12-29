extends RefCounted
## Firmas del Asesino: casi invisible y seco. Tajos finísimos, gotas, hilo de sangre, vapor verde, sombra corta
## y destello de punta. Sin esferas ni círculos.

const ACERO := [Color(0.93, 0.96, 1.0), Color(0.3, 0.36, 0.45)]
const SANGRE := [Color(0.6, 0.01, 0.02), Color(0.22, 0.0, 0.0)]
const SOMBRA := [Color(0.015, 0.0, 0.03), Color(0.14, 0.09, 0.2)]
const VENENO := [Color(0.5, 0.9, 0.12), Color(0.08, 0.24, 0.02)]
const PALIDO := [Color(0.72, 0.8, 0.82), Color(0.25, 0.3, 0.34)]

## Malla | movimiento | material, una por técnica.
const HUELLAS := [
	"pelo_diagonal|latigazo|acero", "dagas_mellizas|orbitan|acero", "hilo_ondulado|vuelve_a_la_mano|sangre",
	"aguja_fina|vuela_recta|veneno", "arco_de_garganta|barre_y_abre|sangre", "sierpe_en_el_piso|se_desenrosca|sombra",
	"cuchillo_hoja|planea_y_se_clava|acero", "dos_colmillos|muerden|sangre", "gota_espesa|tumba_y_salpica|brea",
	"cuña_lateral|entra_de_costado|sombra", "tres_estocadas|puntea|veneno", "media_luna_girando|bumeran|acero",
	"cortina_de_goterones|cae|sangre", "pua_dentada|taladra|nervio", "estilete_vertical|desciende|acero",
	"capa_hueca|se_deshilacha|sombra", "dardo_con_aletas|serpentea|veneno", "gancho_bajo|arranca_hacia_atras|sangre",
	"frasco|tumba_y_brota_umbela|cicuta", "media_luna_negra|cae_en_diagonal|sombra", "dos_lineas_cruzadas|van_y_vienen|acero",
	"trebol_de_hojas|voltereta|acero", "helice_de_sangre|se_enrosca|sangre", "tridente_de_acero|brota_en_hileras|acero",
	"tajo_ascendente|bombea|sangre", "guadaña_fina|gotea|veneno", "haz_de_agujas|llueve|acero",
	"aliento_palido|se_aspira|vapor", "racimo_de_bolsas|repta|miasma", "firma_en_zigzag|rubrica_y_tacha|sangre"]

## [lado, prep pos, prep rot, remate pos, remate rot, sigue pos, sigue rot, cuerpo, dedos]
const GESTOS := [
	["r", [0.3, -0.16, -0.42], [0, -30, -50], [-0.08, -0.12, -0.66], [-85, 20, 30], [-0.2, -0.16, -0.55], [-90, 45, 50], [0, 0.22, 0], "agarre"],
	["ambas", [0.3, -0.05, -0.38], [30, 0, 20], [0.08, -0.12, -0.7], [-70, 0, 0], [0.1, -0.18, -0.62], [-60, 0, 10], [-0.1, 0, 0], "apunta"],
	["r", [0.12, -0.14, -0.7], [-70, 0, 0], [0.24, -0.2, -0.36], [10, 20, 60], [0.26, -0.24, -0.34], [20, 24, 70], [0.1, -0.12, 0], "garra"],
	["r", [0.14, -0.06, -0.4], [-88, 0, 0], [0.08, -0.08, -0.74], [-90, 0, 0], [0.1, -0.1, -0.68], [-86, 0, 0], [-0.08, 0.1, 0], "apunta"],
	["r", [-0.2, -0.04, -0.42], [-20, 60, 80], [0.34, -0.06, -0.62], [-85, -55, -40], [0.46, -0.1, -0.45], [-70, -75, -60], [0, -0.4, 0], "agarre"],
	["r", [0.2, -0.34, -0.36], [-100, 0, 20], [0.1, -0.3, -0.72], [-95, 10, 0], [0.16, -0.32, -0.6], [-90, 0, 10], [-0.3, 0.1, 0], "agarre"],
	["l", [0.02, -0.16, -0.4], [-30, 45, 90], [0.38, -0.08, -0.66], [-70, -40, -20], [0.42, -0.1, -0.55], [-60, -55, -30], [0, -0.28, 0], "abierta"],
	["r", [0.16, 0.06, -0.46], [30, 0, 0], [0.12, -0.24, -0.66], [-110, 0, 0], [0.12, -0.28, -0.6], [-118, 0, 0], [-0.24, 0, 0], "punio"],
	["r", [0.26, -0.3, -0.34], [-10, 10, 40], [0.12, 0.0, -0.68], [-60, 0, -20], [0.1, 0.04, -0.6], [-40, 0, -30], [0.14, 0.08, 0], "abierta"],
	["l", [0.34, -0.1, -0.36], [0, 70, 30], [0.04, -0.1, -0.68], [-80, 30, 0], [-0.06, -0.14, -0.6], [-80, 45, -10], [0, 0.34, 0.06], "canto"],
	["r", [0.18, -0.18, -0.4], [-80, 0, 0], [0.1, -0.14, -0.74], [-92, 0, 0], [0.18, -0.18, -0.46], [-80, 0, 0], [-0.06, 0.08, 0], "agarre"],
	["r", [0.42, 0.02, -0.38], [10, -40, -40], [0.0, -0.16, -0.62], [-80, 40, 40], [-0.24, -0.2, -0.45], [-70, 70, 60], [0, 0.3, 0], "agarre"],
	["ambas", [0.1, -0.1, -0.44], [20, 30, 0], [0.34, -0.2, -0.54], [-40, -20, -30], [0.36, -0.24, -0.5], [-50, -25, -35], [0.08, 0, 0], "abierta"],
	["r", [0.24, -0.04, -0.34], [-60, 20, 90], [0.06, -0.1, -0.72], [-90, 0, -90], [0.08, -0.12, -0.66], [-88, 0, -60], [-0.1, 0.16, 0], "apunta"],
	["ambas", [0.1, 0.14, -0.44], [160, 0, 0], [0.06, -0.26, -0.56], [-175, 0, 0], [0.06, -0.3, -0.54], [-178, 0, 0], [-0.34, 0, 0], "punio"],
	["r", [0.0, -0.18, -0.52], [-60, 40, 40], [0.34, -0.28, -0.3], [20, -30, -30], [0.36, -0.32, -0.28], [30, -35, -40], [0.26, -0.2, 0], "relajada"],
	["l", [0.3, -0.18, -0.34], [-70, -20, -60], [0.1, -0.04, -0.7], [-86, 0, -20], [0.04, -0.06, -0.66], [-84, 10, 0], [0, 0.18, 0], "apunta"],
	["r", [0.3, -0.34, -0.66], [-110, -40, -20], [0.22, -0.22, -0.34], [-30, 30, 60], [0.14, -0.2, -0.3], [-20, 40, 70], [-0.14, -0.26, 0], "garra"],
	["l", [0.24, 0.04, -0.3], [50, 10, 20], [0.16, -0.06, -0.66], [-60, 0, 40], [0.12, -0.14, -0.6], [-90, 0, 50], [0.16, 0.14, 0], "abierta"],
	["r", [0.34, 0.1, -0.4], [50, -20, -30], [-0.02, -0.28, -0.62], [-120, 30, 40], [-0.14, -0.34, -0.5], [-130, 40, 50], [-0.26, 0.26, 0], "agarre"],
	["ambas", [0.34, -0.1, -0.44], [-10, -40, -60], [-0.04, -0.14, -0.64], [-80, 40, 40], [0.3, -0.12, -0.46], [-20, -30, -50], [0, 0.12, 0], "agarre"],
	["r", [0.2, -0.02, -0.3], [80, 0, 0], [0.16, -0.12, -0.7], [-60, 0, 0], [0.18, -0.16, -0.62], [-90, 0, 20], [-0.2, 0.06, 0], "punio"],
	["r", [0.08, -0.04, -0.62], [-50, 0, -40], [0.2, -0.16, -0.4], [0, 0, 80], [0.22, -0.2, -0.38], [10, 0, 110], [0.06, -0.2, 0], "conjuro"],
	["l", [0.18, -0.3, -0.34], [-30, -10, -20], [0.14, -0.2, -0.68], [-100, 0, 0], [0.14, -0.14, -0.66], [-70, 0, 0], [-0.18, 0.1, 0], "canto"],
	["r", [0.24, -0.32, -0.4], [-130, 0, 30], [0.04, 0.02, -0.66], [-40, 20, 0], [-0.04, 0.1, -0.54], [0, 30, -20], [0.2, 0.2, 0], "agarre"],
	["l", [0.3, 0.0, -0.4], [-40, -50, -90], [-0.02, -0.14, -0.62], [-90, 30, 20], [-0.08, -0.22, -0.52], [-105, 40, 30], [-0.08, 0.3, -0.08], "agarre"],
	["ambas", [0.14, 0.1, -0.4], [60, 0, 0], [0.2, -0.1, -0.68], [-80, 0, 0], [0.24, -0.18, -0.6], [-95, 0, 0], [0.18, 0, 0], "abierta"],
	["r", [0.04, -0.1, -0.36], [40, 30, 50], [0.14, -0.14, -0.66], [-90, 0, 0], [0.08, -0.08, -0.42], [20, 20, 40], [0.1, 0.06, 0], "agarre"],
	["l", [0.24, -0.34, -0.36], [-20, 0, 40], [0.22, -0.02, -0.6], [-20, -20, 0], [0.3, 0.04, -0.52], [0, -30, -20], [0.16, -0.1, 0], "garra"],
	["r", [0.34, 0.06, -0.36], [20, -10, -20], [0.02, -0.08, -0.7], [-85, 30, 20], [0.3, -0.3, -0.5], [-120, -20, -20], [-0.16, -0.18, 0], "apunta"]]

static func huella(i: int) -> String:
	return HUELLAS[i] if i >= 0 and i < HUELLAS.size() else ""

static func materiales() -> Array[Material]:
	return [_filo(), _vapor()]

static func gesto(i: int, _spec: SpellSpec) -> Dictionary:
	var g: Array = GESTOS[i]
	return Firma.armar_gesto(g[0], [_v(g[1]), _v(g[2])], [_v(g[3]), _v(g[4])], [_v(g[5]), _v(g[6])], _v(g[7]), StringName(g[8]))

static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])

# ---------------- piezas ----------------

static func _filo() -> ShaderMaterial:
	return VfxLib.mat("firma_asesino_filo")

static func _vapor() -> ShaderMaterial:
	return VfxLib.mat("firma_asesino_vapor")

## Forma plana en XY, abanico desde el centro (vale para siluetas estrelladas). UV.y 1 = borde.
static func _poli(clave: String, pts: Array) -> Mesh:
	return Firma.malla("as_" + clave, func() -> Mesh:
		var mn := Vector2(INF, INF)
		var mx := -mn
		var c := Vector2.ZERO
		for p: Vector2 in pts:
			mn = mn.min(p)
			mx = mx.max(p)
			c += p / pts.size()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in pts.size():
			for v: Array in [[c, 0.0], [pts[k], 1.0], [pts[(k + 1) % pts.size()], 1.0]]:
				var p: Vector2 = v[0]
				st.set_uv(Vector2((p.x - mn.x) / maxf(mx.x - mn.x, 0.001), v[1]))
				st.add_vertex(Vector3(p.x, p.y, 0.0))
		return st.commit())

## Trazo en XY que sigue punto(t), afinado en las puntas. UV.x = avance del trazo.
static func _cinta(clave: String, punto: Callable, ancho: float, tramos := 24) -> Mesh:
	return Firma.malla("as_" + clave, func() -> Mesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for k in tramos + 1:
			var t := float(k) / tramos
			var p: Vector2 = punto.call(t)
			var d: Vector2 = (punto.call(minf(t + 0.01, 1.0)) - punto.call(maxf(t - 0.01, 0.0))).normalized()
			var lado := d.orthogonal() * ancho * 0.5 * clampf(minf(t, 1.0 - t) * 5.0, 0.08, 1.0)
			for s: float in [-1.0, 1.0]:
				st.set_uv(Vector2(t, s))
				st.add_vertex(Vector3(p.x + lado.x * s, p.y + lado.y * s, 0.0))
		return st.commit())

static func _recta() -> Mesh:
	return _cinta("recta", func(t: float) -> Vector2: return Vector2(t - 0.5, 0.0), 1.0, 8)

static func _aguja() -> Mesh:
	return _poli("aguja", [Vector2(0.5, 0), Vector2(0.1, 0.035), Vector2(-0.5, 0), Vector2(0.1, -0.035)])

static func _daga() -> Mesh:
	return _poli("daga", [Vector2(0.5, 0), Vector2(0.12, 0.11), Vector2(-0.12, 0.05), Vector2(-0.14, 0.14), Vector2(-0.2, 0.04),
		Vector2(-0.48, 0.035), Vector2(-0.48, -0.035), Vector2(-0.2, -0.04), Vector2(-0.14, -0.14), Vector2(-0.12, -0.05), Vector2(0.12, -0.11)])

static func _gota() -> Mesh:
	return _poli("gota", [Vector2(0.5, 0), Vector2(0.05, 0.1), Vector2(-0.22, 0.2), Vector2(-0.42, 0.13), Vector2(-0.5, 0),
		Vector2(-0.42, -0.13), Vector2(-0.22, -0.2), Vector2(0.05, -0.1)])

static func _diente() -> Mesh:
	return _poli("diente", [Vector2(-0.14, 0), Vector2(0.14, 0), Vector2(0.11, -0.3), Vector2(0.0, -0.62), Vector2(-0.02, -0.3)])

static func _p(n: Node3D, m: Mesh, col: Array, pos := Vector3.ZERO, rot := Vector3.ZERO, esc := Vector3.ONE, brillo := 1.0) -> MeshInstance3D:
	var mi := Firma.pieza(n, m, _filo(), Transform3D.IDENTITY, {&"col_a": col[0], &"col_b": col[1], &"brillo": brillo})
	mi.position = pos
	mi.rotation_degrees = rot
	mi.scale = esc
	return mi

static func _humo(n: Node3D, pos: Vector3, tam: Vector2, col: Array = VENENO, densidad := 0.7) -> MeshInstance3D:
	var mi := Firma.pieza(n, VfxLib.mesh(&"quad"), _vapor(), Transform3D.IDENTITY,
		{&"col_a": col[0], &"col_b": col[1], &"densidad": densidad, &"semilla": fposmod(pos.x * 7.3 + pos.z * 3.1 + tam.y, 1.0)})
	mi.position = pos
	mi.scale = Vector3(tam.x, tam.y, 1.0)
	return mi

static func _grupo(n: Node3D, pos := Vector3.ZERO) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	n.add_child(g)
	return g

## El trazo aparece de punta a punta en `dur` segundos; cola < 1 lo vuelve un latigazo que se escapa.
static func _trazo(n: VfxNode, mi: MeshInstance3D, t0: float, dur: float, cola := 2.0) -> void:
	mi.set_instance_shader_parameter(&"avance", 0.0)
	mi.set_instance_shader_parameter(&"cola", cola)
	n.tracks.append(func(age: float, _d: float) -> void:
		var x := clampf((age - t0) / dur, 0.0, 2.0)
		mi.set_instance_shader_parameter(&"avance", x if cola > 1.0 else x * (1.0 + cola)))

## Mueve un nodo de `a` a `b` entre t0 y t0+dur (frena al llegar).
static func _ir(n: VfxNode, x: Node3D, a: Vector3, b: Vector3, t0: float, dur: float) -> void:
	x.position = a
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf((age - t0) / dur, 0.0, 1.0)
		x.position = a.lerp(b, 1.0 - (1.0 - t) * (1.0 - t)))

static func _gotas(n: Node3D, pos: Vector3, cantidad := 0.6, radio := 0.05) -> void:
	VfxParticles.add(n, &"gotas", &"sangre", 1.0, radio, cantidad, true, pos)

static func _destello(n: VfxNode, pos: Vector3, tam: float, t0 := 0.0) -> void:
	var g := _grupo(n, pos)
	for r: float in [0.0, 90.0]:
		_p(g, _aguja(), ACERO, Vector3.ZERO, Vector3(0, 0, r), Vector3.ONE * tam, 2.5)
	n.tracks.append(func(age: float, _d: float) -> void:
		g.scale = Vector3.ONE * maxf(0.001, 1.0 - absf(age - t0 - 0.05) / 0.09))

## Efecto suelto mirando hacia `dir` (-Z adelante).
static func _en(spec: SpellSpec, pos: Vector3, dir: Vector3, vida: float) -> VfxNode:
	var n := Firma.nuevo(spec, pos, vida, vida * 0.45)
	n.global_basis = Firma.rumbo(dir)
	return n

## Maestría y especialización: una gota o una muesca más bajo el golpe.
static func _extra(n: Node3D, spec: SpellSpec, pos: Vector3) -> void:
	if spec == null:
		return
	for k in spec.mastery:
		_p(n, _gota(), SANGRE, pos + Vector3((k - 1) * 0.11, -0.3 - k * 0.03, 0), Vector3(0, 0, -90), Vector3.ONE * 0.09)
	if spec.path != "":
		_p(n, _aguja(), ACERO, pos + Vector3(0, -0.45, 0), Vector3.ZERO, Vector3(0.45, 0.5, 1))

# ---------------- carga ----------------

static func carga(i: int, spec: SpellSpec, _ancla: Node3D) -> VfxNode:
	var n := Firma.nodo(spec, 0.12)
	var g := _grupo(n)
	var y := Vector3.UP
	# Cada preparación: su material sobre el arma (+Y) y su movimiento; `q` = sobrecarga.
	var mover := func(_a: float, _q: float) -> void: pass
	match i:
		0: # un brillo que recorre el filo
			var p := _p(g, _aguja(), ACERO, Vector3.ZERO, Vector3(0, 0, 90), Vector3(0.14, 0.5, 1), 2.4)
			mover = func(a: float, _q: float) -> void: p.position = y * (fposmod(a * 0.9, 0.35) - 0.05)
		1: # dos hojas que se separan
			var p := _p(g, _daga(), ACERO, Vector3.ZERO, Vector3(0, 0, 90), Vector3.ONE * 0.2)
			var p2 := _p(g, _daga(), PALIDO, Vector3.ZERO, Vector3(0, 0, 90), Vector3.ONE * 0.2)
			mover = func(_a: float, q: float) -> void:
				p.position = Vector3(0.015 + 0.06 * q, 0.1, 0)
				p2.position = Vector3(-0.015 - 0.06 * q, 0.1, 0)
		2: # hilo rojo que se ovilla en el puño
			var p := _p(g, _cinta("ovillo", func(t: float) -> Vector2: return Vector2.from_angle(t * 14.0) * (0.02 + 0.07 * t), 0.012, 60), SANGRE)
			mover = func(a: float, q: float) -> void:
				p.rotation.z = -a * 4.0
				p.scale = Vector3.ONE * (1.2 - 0.5 * q)
		3: # gota verde en la punta de la aguja
			_p(g, _aguja(), ACERO, y * 0.14, Vector3(0, 0, 90), Vector3(0.24, 0.6, 1))
			var p := _p(g, _gota(), VENENO, y * 0.27, Vector3(0, 0, 90), Vector3.ONE * 0.04, 1.8)
			mover = func(a: float, q: float) -> void: p.scale = Vector3.ONE * (0.02 + 0.05 * q + 0.008 * sin(a * 9.0))
		4: # línea horizontal que se tensa
			var p := _p(g, _recta(), ACERO, y * 0.12, Vector3.ZERO, Vector3(0.05, 0.004, 1), 2.0)
			mover = func(_a: float, q: float) -> void: p.scale.x = 0.06 + 0.3 * q
		5: # sombra que se enrosca por la muñeca
			var p := _p(g, _cinta("muneca", func(t: float) -> Vector2: return Vector2(sin(t * 12.0) * 0.07, t * 0.3 - 0.2), 0.035, 40), SOMBRA)
			mover = func(a: float, _q: float) -> void: p.rotation.y = a * 6.0
		6: # las hojas se abren en abanico
			var hojas: Array[MeshInstance3D] = []
			for k in 4:
				var h := _grupo(g)
				hojas.append(_p(h, _daga(), ACERO, y * 0.09, Vector3(0, 0, 90), Vector3.ONE * 0.13))
			mover = func(_a: float, q: float) -> void:
				for k in 4:
					(hojas[k].get_parent() as Node3D).rotation.z = (k - 1.5) * (0.12 + 0.4 * q)
		7: # dos colmillos que se abren como boca
			var a1 := _p(g, _diente(), PALIDO, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.13)
			var a2 := _p(g, _diente(), PALIDO, Vector3.ZERO, Vector3(180, 0, 0), Vector3.ONE * 0.13)
			mover = func(_a: float, q: float) -> void:
				a1.position.y = 0.08 + 0.09 * q
				a2.position.y = 0.06 - 0.09 * q
		8: # brea que se estira sin soltarse
			var p := _p(g, _gota(), SOMBRA, Vector3.ZERO, Vector3(0, 0, -90), Vector3.ONE * 0.08)
			mover = func(a: float, q: float) -> void:
				var s := fposmod(a * 0.7, 1.0)
				p.position.y = -0.09 * s
				p.scale = Vector3(0.07 + 0.12 * s, 0.09 + 0.07 * q, 1)
		9: # una venda de sombra que cruza de lado
			var p := _p(g, _recta(), SOMBRA, y * 0.14, Vector3(0, 0, -12), Vector3(0.34, 0.05, 1))
			mover = func(a: float, q: float) -> void: p.position.x = 0.14 * (1.0 - q) + 0.01 * sin(a * 5.0)
		10: # la punta vibra en tres posiciones
			var ps: Array[MeshInstance3D] = []
			for k in 3:
				ps.append(_p(g, _aguja(), VENENO if k else ACERO, Vector3((k - 1) * 0.03, 0.14, 0), Vector3(0, 0, 90), Vector3(0.14, 0.6, 1)))
			mover = func(a: float, _q: float) -> void:
				for k in 3:
					ps[k].position.y = 0.14 + 0.05 * maxf(0.0, sin(a * 16.0 - k * 2.1))
		11: # la cuchilla curva gira en el dedo
			var p := _p(g, _cinta("hoz_chica", func(t: float) -> Vector2: return Vector2.from_angle(t * 3.6) * 0.09, 0.035), ACERO)
			mover = func(a: float, q: float) -> void: p.rotation.z = a * (6.0 + 14.0 * q)
		12: # dos gotas que corren por el filo hacia la palma
			var ps := [_p(g, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 0, -90), Vector3.ONE * 0.05),
				_p(g, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 0, -90), Vector3.ONE * 0.05)]
			mover = func(a: float, _q: float) -> void:
				for k in 2:
					(ps[k] as Node3D).position = Vector3((k - 0.5) * 0.02, 0.24 - fposmod(a * 0.35 + k * 0.5, 1.0) * 0.3, 0)
		13: # púa que chisporrotea en zigzag
			var p := _p(g, _cinta("nervio_chico", func(t: float) -> Vector2: return Vector2((0.035 if int(t * 10.0) % 2 else -0.035), t * 0.26), 0.012, 10), VENENO, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, 2.2)
			mover = func(a: float, q: float) -> void: p.scale = Vector3(1.0 if int(a * 14.0) % 2 else -1.0, 0.6 + 0.5 * q, 1)
		14: # estilete invertido que sube lento
			var p := _p(g, _daga(), ACERO, Vector3.ZERO, Vector3(0, 0, -90), Vector3(0.3, 0.14, 1))
			mover = func(_a: float, q: float) -> void: p.position.y = -0.05 + 0.2 * q
		15: # jirones de capa que se desprenden hacia atrás
			var ps: Array[MeshInstance3D] = []
			for k in 4:
				ps.append(_p(g, _recta(), SOMBRA, Vector3((k - 1.5) * 0.035, 0, 0), Vector3(0, 0, 90), Vector3(0.1, 0.014, 1)))
			mover = func(a: float, _q: float) -> void:
				for k in 4:
					var s := fposmod(a * 1.3 + k * 0.27, 1.0)
					ps[k].position.y = 0.12 - 0.26 * s
					ps[k].scale.x = 0.14 * (1.0 - s) + 0.001
		16: # tres dardos entre los dedos
			var ps: Array[MeshInstance3D] = []
			for k in 3:
				ps.append(_p(g, _aguja(), VENENO, Vector3((k - 1) * 0.035, 0.07, 0), Vector3(0, 0, 90 - (k - 1) * 14), Vector3(0.2, 0.5, 1)))
			mover = func(a: float, q: float) -> void:
				for k in 3:
					ps[k].position.y = 0.04 + 0.08 * clampf(q * 3.0 - k, 0.0, 1.0) + 0.006 * sin(a * 7.0 + k)
		17: # gancho que se arrastra hacia el cuerpo
			var p := _p(g, _cinta("gancho_chico", func(t: float) -> Vector2: return Vector2(-0.11 * sin(t * 2.6), t * 0.24 if t < 0.7 else 0.168 - (t - 0.7) * 0.2), 0.022), SANGRE)
			mover = func(a: float, q: float) -> void: p.position = Vector3(0, -0.03 * q, 0.03 * sin(a * 3.0))
		18: # frasco que se agita y suelta vapor
			var p := _p(g, _frasco(), VENENO, y * 0.1, Vector3.ZERO, Vector3.ONE * 0.11)
			_humo(g, y * 0.2, Vector2(0.05, 0.08))
			mover = func(a: float, q: float) -> void: p.rotation.z = sin(a * (8.0 + 10.0 * q)) * 0.4
		19: # el filo se ennegrece de abajo hacia arriba
			var p := _p(g, _aguja(), SOMBRA, Vector3.ZERO, Vector3(0, 0, 90), Vector3(0.3, 1.6, 1))
			_trazo(n, p, 0.0, 0.7)
			mover = func(a: float, _q: float) -> void: p.position = Vector3(0.008 * sin(a * 4.0), 0.14, 0)
		20: # dos filos que se cruzan en tijera
			var p := _p(g, _aguja(), ACERO, y * 0.12, Vector3.ZERO, Vector3(0.24, 0.7, 1))
			var p2 := _p(g, _aguja(), SANGRE, y * 0.12, Vector3.ZERO, Vector3(0.24, 0.7, 1))
			mover = func(a: float, q: float) -> void:
				var r := deg_to_rad(90.0 - (15.0 + 35.0 * q) * absf(sin(a * 4.0)))
				p.rotation.z = r
				p2.rotation.z = PI - r
		21: # trébol de hojas que se balancea
			var p := _p(g, _trebol(), ACERO, y * 0.1, Vector3.ZERO, Vector3.ONE * 0.16)
			mover = func(a: float, q: float) -> void: p.rotation = Vector3(a * (2.0 + 7.0 * q), 0, 0.4)
		22: # hélice roja que trepa
			var p := _p(g, _cinta("helice_chica", func(t: float) -> Vector2: return Vector2(sin(t * 16.0) * 0.05 * (1.0 - t), t * 0.28 - 0.08), 0.014, 48), SANGRE)
			mover = func(a: float, _q: float) -> void:
				p.scale.x = cos(a * 7.0)
				p.position.y = 0.02 * sin(a * 3.0)
		23: # púas de acero que brotan del guante
			var ps: Array[MeshInstance3D] = []
			for k in 3:
				ps.append(_p(g, _diente(), ACERO, Vector3((k - 1) * 0.04, 0.02, 0), Vector3(180, 0, (k - 1) * 18), Vector3.ONE * 0.001))
			mover = func(_a: float, q: float) -> void:
				for k in 3:
					ps[k].scale = Vector3.ONE * (0.04 + 0.11 * clampf(q * 2.0 - k * 0.3, 0.0, 1.0))
		24: # pulso: línea roja que late
			var p := _p(g, _cinta("latido", func(t: float) -> Vector2: return Vector2(t * 0.24 - 0.12, 0.06 * sin(t * PI * 6.0) * exp(-pow((t - 0.5) * 5.0, 2.0))), 0.012, 48), SANGRE, y * 0.12, Vector3(0, 0, 55))
			mover = func(a: float, q: float) -> void: p.scale = Vector3.ONE * (1.0 + (0.2 + 0.5 * q) * pow(maxf(0.0, sin(a * 7.0)), 6.0))
		25: # hilo de telaraña con la marca de viuda
			_p(g, _recta(), PALIDO, y * 0.02, Vector3(0, 0, 90), Vector3(0.3, 0.004, 1))
			var p := _p(g, _reloj(), SANGRE, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.07)
			mover = func(a: float, q: float) -> void:
				p.position.y = 0.16 - 0.18 * q
				p.rotation.y = a * 5.0
		26: # manojo de agujas que se levanta
			var ps: Array[MeshInstance3D] = []
			for k in 6:
				ps.append(_p(g, _aguja(), ACERO, Vector3.ZERO, Vector3(0, 0, 90 + (k - 2.5) * 6), Vector3(0.18, 0.4, 1)))
			mover = func(_a: float, q: float) -> void:
				for k in 6:
					ps[k].position = Vector3((k - 2.5) * 0.02, 0.05 + 0.16 * clampf(q * 6.0 - k, 0.0, 1.0), 0)
		27: # vaho pálido que entra en la hoja
			var p := _humo(g, y * 0.2, Vector2(0.09, 0.16), PALIDO, 0.6)
			mover = func(a: float, _q: float) -> void:
				var s := fposmod(a * 1.1, 1.0)
				p.position = Vector3(0, 0.3 - 0.22 * s, -0.08 * (1.0 - s))
				p.scale = Vector3(0.09 * (1.0 - s) + 0.01, 0.16 * (1.0 - s) + 0.02, 1)
		28: # bolsas que hierven en la mano
			var ps: Array[MeshInstance3D] = []
			for k in 3:
				ps.append(_p(g, _gota(), VENENO, Vector3((k - 1) * 0.045, 0.03 * (k % 2), 0), Vector3(0, 0, 90), Vector3.ONE * 0.06))
			_humo(g, y * 0.09, Vector2(0.11, 0.09))
			mover = func(a: float, q: float) -> void:
				for k in 3:
					ps[k].scale = Vector3.ONE * (0.05 + 0.04 * q) * (1.0 + 0.35 * sin(a * 11.0 + k * 2.0))
		29: # rúbrica que se escribe en el aire
			var p := _p(g, _zigzag(), SANGRE, y * 0.12, Vector3.ZERO, Vector3.ONE * 0.2, 1.8)
			_trazo(n, p, 0.05, 0.8)
	n.tracks.append(func(a: float, _d: float) -> void: mover.call(a, Firma.carga_de(n)))
	return n

static func _frasco() -> Mesh:
	return _poli("frasco", [Vector2(-0.14, 0.5), Vector2(0.14, 0.5), Vector2(0.14, 0.2), Vector2(0.36, -0.14), Vector2(0.28, -0.45),
		Vector2(-0.28, -0.45), Vector2(-0.36, -0.14), Vector2(-0.14, 0.2)])

static func _trebol() -> Mesh:
	return _poli("trebol", [Vector2(0.5, 0), Vector2(0.08, 0.1), Vector2(-0.25, 0.43), Vector2(-0.13, 0), Vector2(-0.25, -0.43), Vector2(0.08, -0.1)])

static func _reloj() -> Mesh:
	return _poli("reloj", [Vector2(-0.3, 0.5), Vector2(0.3, 0.5), Vector2(0.03, 0), Vector2(0.3, -0.5), Vector2(-0.3, -0.5), Vector2(-0.03, 0)])

static func _zigzag() -> Mesh:
	var pts := [Vector2(-0.5, 0.3), Vector2(0.15, 0.38), Vector2(-0.3, -0.25), Vector2(0.1, -0.02), Vector2(0.5, -0.32)]
	return _cinta("zigzag", func(t: float) -> Vector2:
		var x := minf(t * 4.0, 3.999)
		return (pts[int(x)] as Vector2).lerp(pts[int(x) + 1], x - int(x)), 0.045, 64)

# ---------------- salida ----------------

static func salida(i: int, spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	var n := _en(spec, desde, dir, 0.7 if i in [5, 15] else 0.38)
	var r := spec.range if spec.range > 0.0 else 3.0
	var z := -minf(r * 0.55, 1.9) # plano del tajo, delante del ojo
	var w := r * 0.5
	var c := Vector3(0, -0.2, z)
	match i:
		0:
			var p := _p(n, _cinta("s0", func(t: float) -> Vector2: return Vector2(t - 0.5, (t - 0.5) * 0.55), 0.011), ACERO, c, Vector3.ZERO, Vector3(w * 1.3, w * 1.3, 1), 2.0)
			_trazo(n, p, 0.0, 0.07, 0.8)
		1:
			for s: float in [-1.0, 1.0]:
				var p := _p(n, _recta(), ACERO, Vector3(s * 0.22, -0.28, -0.9), Vector3(0, s * 20, s * 35), Vector3(0.6, 0.01, 1), 1.6)
				_trazo(n, p, 0.0, 0.09, 0.6)
		2: # el hilo sale de lejos y vuelve a la mano
			var p := _p(n, _cinta("s2", func(t: float) -> Vector2: return Vector2(t, sin(t * 19.0) * 0.05 * (1.0 - t)), 0.014, 60), SANGRE,
				Vector3(0.16, -0.28, z - w * 0.6), Vector3(0, -90, 0), Vector3(absf(z) + w * 0.6 - 0.5, 1, 1), 1.5)
			_trazo(n, p, 0.02, 0.22, 0.7)
		3:
			var p := _p(n, _aguja(), VENENO, Vector3(0.2, -0.22, -0.9), Vector3(0, 90, 0), Vector3(0.9, 0.7, 1), 1.6)
			_ir(n, p, Vector3(0.2, -0.22, -0.8), Vector3(0.05, -0.15, -1.8), 0.0, 0.12)
		4: # un arco ancho y finísimo a la altura del cuello
			var p := _p(n, _cinta("s4", func(t: float) -> Vector2: return Vector2(t - 0.5, -0.12 * sin(t * PI)), 0.016, 40), ACERO,
				Vector3(0, -0.02, z), Vector3(12, 0, 0), Vector3(r * 0.9, r * 0.9, 1), 2.2)
			_trazo(n, p, 0.0, 0.11, 0.7)
		5: # sierpe de sombra que se desenrosca hacia adelante
			var y := Firma.piso(desde).y - desde.y + 0.04
			var p := _p(n, _cinta("s5", func(t: float) -> Vector2: return Vector2(sin(t * 16.0) * 0.34 * (1.0 - t * 0.5), t), 0.12, 60), SOMBRA,
				Vector3(0, y, -0.4), Vector3(-90, 0, 0), Vector3(1, 5.0, 1))
			_trazo(n, p, 0.0, 0.3, 0.75)
		6:
			for k in 5:
				var a := (k - 2) * 14.0
				var p := _p(n, _aguja(), ACERO, Vector3(sin(deg_to_rad(a)) * 0.6, -0.24, -1.0), Vector3(0, 90 - a, 0), Vector3(0.55, 0.45, 1), 1.6)
				_trazo(n, p, k * 0.012, 0.1, 0.55)
		7: # mandíbula que se cierra
			for s: float in [1.0, -1.0]:
				var boca := _grupo(n)
				for k in 4:
					_p(boca, _diente(), PALIDO, Vector3((k - 1.5) * 0.2, -0.06 * absf(k - 1.5) * s, 0), Vector3(0 if s > 0 else 180, 0, 0), Vector3.ONE * (0.42 if k == 0 or k == 3 else 0.24))
				_p(boca, _cinta("s7", func(t: float) -> Vector2: return Vector2(t - 0.5, -0.45 * pow(t - 0.5, 2.0)), 0.03), SANGRE, Vector3.ZERO, Vector3.ZERO, Vector3(0.85, s, 1))
				_ir(n, boca, c + Vector3(0, s * 0.7, 0), c + Vector3(0, s * 0.17, 0), 0.0, 0.09)
		8:
			for k in 5:
				var p := _p(n, _gota(), SOMBRA, Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * (0.2 - k * 0.025))
				_ir(n, p, Vector3(0.22, -0.3, -0.7), Vector3((k - 2) * 0.09, -0.05 - 0.05 * k, -1.2 - 0.1 * k), 0.0, 0.2)
		9: # cuña de sombra que entra desde fuera de la vista
			var p := _p(n, _poli("cuna", [Vector2(0.5, 0), Vector2(-0.5, 0.17), Vector2(-0.3, 0), Vector2(-0.5, -0.17)]), SOMBRA, c, Vector3(0, 0, 8), Vector3.ONE * w)
			_ir(n, p, Vector3(-w * 1.4, 0.05, z), Vector3(-w * 0.2, -0.18, z), 0.0, 0.11)
			_destello(n, Vector3(w * 0.28, -0.18, z), 0.22, 0.1)
		10: # tres estocadas cortas, una tras otra
			for k in 3:
				var fin := Vector3((k - 1) * 0.24, -0.16 + 0.14 * (1 - absi(k - 1)), z)
				var p := _p(n, _aguja(), ACERO if k != 2 else VENENO, fin, Vector3(0, 90 + (k - 1) * 8, 0), Vector3(0.8, 0.8, 1), 1.8)
				_trazo(n, p, k * 0.06, 0.05, 0.9)
				_destello(n, fin + Vector3(0, 0, -0.25), 0.13, k * 0.06)
		11:
			var p := _p(n, _cinta("s11", func(t: float) -> Vector2: return Vector2.from_angle(lerpf(2.9, 0.1, t)) * 0.5, 0.04), ACERO, Vector3(0.1, -0.45, -1.2), Vector3(-40, 0, 0), Vector3.ONE * 0.9)
			_trazo(n, p, 0.0, 0.12, 0.5)
		12: # línea de sangre de la que cuelgan goterones
			var p := _p(n, _recta(), SANGRE, Vector3(0, 0.08, z), Vector3.ZERO, Vector3(w * 1.3, 0.018, 1))
			_trazo(n, p, 0.0, 0.08)
			for k in 7:
				var h := 0.12 + 0.3 * fposmod(k * 0.37, 1.0)
				var q := _p(n, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 0, -90), Vector3(h, 0.09, 1))
				_ir(n, q, Vector3((k - 3) * w * 0.18, 0.07, z), Vector3((k - 3) * w * 0.18, 0.05 - h * 0.9, z), 0.06 + 0.01 * k, 0.22)
		13:
			var p := _p(n, _pua(), VENENO, Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * 0.6, 1.5)
			_ir(n, p, Vector3(0.2, -0.24, -0.7), Vector3(0.04, -0.14, -1.9), 0.0, 0.13)
			n.tracks.append(func(age: float, _d: float) -> void: p.rotation.x = age * 40.0)
		14: # un estilete que baja derecho
			var p := _p(n, _daga(), ACERO, Vector3.ZERO, Vector3(0, 0, -90), Vector3(1.15, 0.5, 1), 1.6)
			_ir(n, p, Vector3(0, 0.9, z), Vector3(0, -0.2, z), 0.02, 0.1)
			var s := _p(n, _recta(), PALIDO, Vector3(0, 0.45, z), Vector3(0, 0, -90), Vector3(1.2, 0.006, 1), 2.0)
			_trazo(n, s, 0.02, 0.1, 0.6)
		15: # donde estabas queda la capa, y se va en tiras hacia arriba
			var base := Firma.piso(desde).y - desde.y
			for k in 7:
				var x := (k - 3) * 0.085
				var alto := 1.55 - absf(k - 3) * 0.17
				var p := _p(n, _recta(), SOMBRA, Vector3.ZERO, Vector3(0, 0, 90), Vector3(alto, 0.095, 1))
				_ir(n, p, Vector3(x, base + alto * 0.5, -0.9), Vector3(x * 2.4, base + alto * 0.5 + 0.7, -0.9), 0.12 + 0.03 * absf(k - 3), 0.5)
				_trazo(n, p, 0.0, 0.02)
		16:
			var p := _p(n, _cinta("s16", func(t: float) -> Vector2: return Vector2(sin(t * TAU) * 0.12, t - 0.5), 0.02), VENENO, Vector3(0.12, -0.24, -1.3), Vector3(-90, 0, 0), Vector3(1, 1.2, 1), 1.6)
			_trazo(n, p, 0.0, 0.12, 0.6)
		17: # guadaña baja que tira hacia vos
			var p := _p(n, _cinta("s17", func(t: float) -> Vector2: return Vector2(lerpf(-0.45, 0.4, t), 0.5 * sin(t * 2.5)), 0.045), SANGRE, Vector3.ZERO, Vector3(-65, 0, 0), Vector3.ONE * w)
			_trazo(n, p, 0.0, 0.1, 0.9)
			_ir(n, p, Vector3(0, -0.55, z - 0.3), Vector3(0, -0.45, z + 0.5), 0.09, 0.18)
		18:
			var p := _p(n, _frasco(), VENENO, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.2)
			_ir(n, p, Vector3(0.25, -0.2, -0.6), Vector3(0.05, 0.1, -1.6), 0.0, 0.2)
			n.tracks.append(func(age: float, _d: float) -> void: p.rotation.z = age * 22.0)
		19: # media luna negra que cae en diagonal, con su filo pálido
			var m := _cinta("s19", func(t: float) -> Vector2: return Vector2.from_angle(lerpf(1.9, -0.3, t)) * 0.55, 0.2, 32)
			var p := _p(n, m, SOMBRA, c, Vector3(0, 0, 14), Vector3.ONE * w * 1.2)
			_trazo(n, p, 0.0, 0.13, 0.8)
			var f := _p(n, _cinta("s19b", func(t: float) -> Vector2: return Vector2.from_angle(lerpf(1.9, -0.3, t)) * 0.66, 0.012, 32), PALIDO, c, Vector3(0, 0, 14), Vector3.ONE * w * 1.2, 1.6)
			_trazo(n, f, 0.0, 0.13, 0.5)
		20: # dos líneas paralelas que van y vienen
			for k in 2:
				var p := _p(n, _recta(), ACERO if k == 0 else SANGRE, c + Vector3(0, 0.16 - k * 0.3, 0), Vector3(0, k * 180, 22), Vector3(w * 1.25, 0.013, 1), 1.8)
				_trazo(n, p, k * 0.08, 0.07, 0.8)
		21:
			var p := _p(n, _cinta("s21", func(t: float) -> Vector2: return Vector2(t - 0.5, absf(fposmod(t * 4.0, 2.0) - 1.0) * 0.3 - 0.15), 0.016, 32), ACERO, Vector3(0.05, -0.2, -1.3), Vector3.ZERO, Vector3(0.9, 0.9, 1), 1.8)
			_trazo(n, p, 0.0, 0.14, 0.45)
		22: # hélice que se enrosca desde la víctima a la mano
			var m := _cinta("s22", func(t: float) -> Vector2: return Vector2(t, sin(t * 26.0) * 0.14 * (1.0 - t)), 0.016, 80)
			for k in 2:
				var p := _p(n, m, SANGRE, Vector3(0.14, -0.26, z - w * 0.5), Vector3(k * 90, -90, 0), Vector3(absf(z) + w * 0.5 - 0.55, 1, 1), 1.5)
				_trazo(n, p, k * 0.04, 0.24, 0.6)
		23:
			var p := _p(n, _tridente(), ACERO, Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * 0.5, 1.5)
			_ir(n, p, Vector3(0.18, -0.24, -0.7), Vector3(0.02, -0.14, -1.8), 0.0, 0.13)
		24: # tajo de abajo hacia arriba
			var p := _p(n, _cinta("s24", func(t: float) -> Vector2: return Vector2(-0.3 + 0.6 * t, -0.5 + t * t), 0.034), SANGRE, c, Vector3.ZERO, Vector3.ONE * w * 1.1, 1.8)
			_trazo(n, p, 0.0, 0.1, 0.8)
		25: # guadaña fina que deja un reguero verde
			var forma := func(t: float) -> Vector2: return Vector2(cos(lerpf(0.2, 2.8, t)) * 0.5, sin(lerpf(0.2, 2.8, t)) * 0.3 - 0.1)
			var p := _p(n, _cinta("s25", forma, 0.02), ACERO, c, Vector3(0, 0, -18), Vector3.ONE * w * 1.2, 1.8)
			_trazo(n, p, 0.0, 0.12, 0.8)
			for k in 5:
				var v: Vector2 = forma.call(0.1 + k * 0.19)
				var at := p.transform * Vector3(v.x, v.y, 0)
				var q := _p(n, _gota(), VENENO, at, Vector3(0, 0, -90), Vector3.ONE * 0.09)
				_ir(n, q, at, at + Vector3.DOWN * 0.35, 0.08 + 0.02 * k, 0.28)
		26: # rayas verticales que caen delante
			for k in 9:
				var p := _p(n, _aguja(), ACERO, Vector3((k - 4) * 0.2, 0.2, -1.4 - fposmod(k * 0.31, 0.6)), Vector3(0, 0, -90), Vector3(0.7, 0.4, 1), 1.7)
				_trazo(n, p, fposmod(k * 0.071, 0.14), 0.09, 0.5)
		27: # vaho que se aspira hacia la hoja
			for k in 4:
				var q := _humo(n, Vector3.ZERO, Vector2(0.14, 0.3), PALIDO, 0.7)
				_ir(n, q, Vector3((k - 1.5) * 0.35, -0.05 + 0.12 * (k % 2), z - 0.3), Vector3(0.18, -0.3, -0.75), k * 0.03, 0.24)
		28:
			for k in 4:
				var q := _p(n, _gota(), VENENO, Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * 0.14)
				_ir(n, q, Vector3(0.22, -0.3, -0.7), Vector3(cos(k * 1.7) * 0.18, -0.15 + sin(k * 1.7) * 0.14, -1.5), 0.0, 0.18)
			_humo(n, Vector3(0.1, -0.22, -1.1), Vector2(0.28, 0.2), VENENO, 0.5)
		29: # la rúbrica y el punto final
			var p := _p(n, _zigzag(), SANGRE, c, Vector3.ZERO, Vector3.ONE * w * 1.25, 1.6)
			_trazo(n, p, 0.0, 0.16)
			var q := _p(n, _reloj(), SANGRE, c + Vector3(w * 0.75, -w * 0.45, 0), Vector3(0, 0, 45), Vector3.ONE * 0.14, 2.0)
			n.tracks.append(func(age: float, _d: float) -> void: q.visible = age > 0.17)
	return n

static func _pua() -> Mesh:
	return _poli("pua", [Vector2(0.5, 0), Vector2(0.12, 0.05), Vector2(0.02, 0.16), Vector2(-0.04, 0.04), Vector2(-0.24, 0.13),
		Vector2(-0.3, 0.035), Vector2(-0.5, 0), Vector2(-0.3, -0.035), Vector2(-0.24, -0.13), Vector2(-0.04, -0.04), Vector2(0.02, -0.16), Vector2(0.12, -0.05)])

static func _tridente() -> Mesh:
	return _poli("tridente", [Vector2(0.5, 0), Vector2(0.0, 0.07), Vector2(-0.35, 0.34), Vector2(-0.18, 0.04), Vector2(-0.45, 0),
		Vector2(-0.18, -0.04), Vector2(-0.35, -0.34), Vector2(0.0, -0.07)])

# ---------------- proyectiles ----------------

## Dos planos cruzados con el largo sobre -Z: se ve igual de costado que desde atrás.
static func _cruz(n: Node3D, m: Mesh, col: Array, largo: float, pos := Vector3.ZERO, brillo := 1.4) -> Node3D:
	var g := _grupo(n, pos)
	for roll: float in [30.0, 120.0]:
		var mi := _p(g, m, col, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * largo, brillo)
		mi.basis = Basis(Vector3.BACK, deg_to_rad(roll)) * Basis(Vector3.UP, PI / 2.0) * Basis.from_scale(Vector3.ONE * largo)
	return g

static func _estela(n: Node3D, col: Array, largo: float, ancho: float, x := 0.0) -> Node3D:
	var g := _grupo(n)
	for roll: float in [0.0, 90.0]:
		var mi := _p(g, _recta(), col)
		mi.basis = Basis(Vector3.BACK, deg_to_rad(roll)) * Basis(Vector3.UP, -PI / 2.0) * Basis.from_scale(Vector3(largo, ancho, 1))
		mi.position = Vector3(x, 0, largo * 0.55)
	return g

static func proyectil(i: int, spec: SpellSpec) -> VfxNode:
	var n := Firma.nodo(spec, 0.15)
	match i:
		1: # dos dagas que se trenzan
			var g := _grupo(n)
			_cruz(g, _daga(), ACERO, 0.34, Vector3(0.11, 0, 0))
			_cruz(g, _daga(), PALIDO, 0.34, Vector3(-0.11, 0, 0))
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation.z = age * 17.0)
		3: # aguja larga y recta
			_cruz(n, _aguja(), ACERO, 0.6)
			_cruz(n, _gota(), VENENO, 0.09, Vector3(0, 0, -0.3), 2.0)
			_estela(n, VENENO, 0.7, 0.012)
		6: # cuchillo plano que se mece
			var g := _grupo(n)
			_p(g, _daga(), ACERO, Vector3.ZERO, Vector3(-68, 90, 0), Vector3.ONE * 0.42, 1.5)
			_estela(n, ACERO, 0.5, 0.008)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(0, sin(age * 19.0) * 0.35, sin(age * 13.0) * 0.5))
		8: # gota de brea que se estira
			var g := _cruz(n, _gota(), SOMBRA, 0.34, Vector3.ZERO, 1.0)
			_cruz(n, _gota(), [VENENO[1], SOMBRA[0]], 0.14, Vector3(0, 0, 0.3), 1.0)
			n.tracks.append(func(age: float, _d: float) -> void:
				g.scale = Vector3(1.0 - 0.25 * sin(age * 21.0), 1.0 + 0.25 * sin(age * 21.0), 1.0))
		11: # media luna que gira como un bumerán
			var g := _grupo(n)
			_p(g, _cinta("p11", func(t: float) -> Vector2: return Vector2.from_angle(t * 3.4) * 0.5, 0.2), ACERO, Vector3.ZERO, Vector3(-72, 0, 0), Vector3.ONE * 0.44, 1.5)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(0, age * 28.0, 0.35))
		13: # púa dentada que taladra
			var g := _cruz(n, _pua(), ACERO, 0.46)
			_cruz(n, _pua(), VENENO, 0.2, Vector3(0, 0, -0.24), 2.2)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation.z = age * 34.0)
		16: # dardo con aletas que serpentea
			var g := _grupo(n)
			_cruz(g, _aguja(), PALIDO, 0.36)
			_cruz(g, _trebol(), VENENO, 0.13, Vector3(0, 0, 0.17))
			_estela(g, VENENO, 0.55, 0.014)
			n.tracks.append(func(age: float, _d: float) -> void: g.position.x = sin(age * 26.0) * 0.09)
		18: # frasco que da tumbos
			var g := _grupo(n)
			for yaw: float in [0.0, 90.0]:
				_p(g, _frasco(), VENENO, Vector3.ZERO, Vector3(0, yaw, 0), Vector3.ONE * 0.22)
				_p(g, _recta(), PALIDO, Vector3(0, 0.12, 0), Vector3(0, yaw, 0), Vector3(0.09, 0.03, 1))
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(age * 13.0, 0, age * 5.0))
		21: # trébol de tres hojas dando volteretas
			var g := _grupo(n)
			_p(g, _trebol(), ACERO, Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * 0.4, 1.6)
			_estela(n, ACERO, 0.4, 0.01)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation.x = -age * 24.0)
		23: # tridente de acero
			var g := _cruz(n, _tridente(), ACERO, 0.42)
			_estela(n, SOMBRA, 0.45, 0.03)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation.z = age * 9.0)
		26: # haz de agujas en picada
			var g := _grupo(n)
			g.rotation.x = -0.3
			for k in 5:
				_cruz(g, _aguja(), ACERO, 0.32, Vector3(cos(k * 1.26) * 0.11, sin(k * 1.26) * 0.11, fposmod(k * 0.17, 0.3)), 1.7)
		28: # racimo de bolsas que laten y humean
			var g := _grupo(n)
			for k in 4:
				_cruz(g, _gota(), VENENO, 0.17, Vector3(cos(k * 1.57) * 0.09, sin(k * 1.57) * 0.09, k * 0.04), 1.1)
			_humo(n, Vector3(0, 0, 0.18), Vector2(0.24, 0.24))
			n.tracks.append(func(age: float, _d: float) -> void:
				g.rotation.z = age * 4.0
				g.scale = Vector3.ONE * (1.0 + 0.2 * sin(age * 15.0)))
		_:
			n.free()
			return null
	for k in spec.mastery:
		_cruz(n, _gota(), SANGRE, 0.05, Vector3(0, 0, 0.3 + k * 0.14))
	return n

# ---------------- impacto ----------------

static func impacto(i: int, spec: SpellSpec, pos: Vector3, normal: Vector3) -> VfxNode:
	var n := _en(spec, pos + normal * 0.12, -normal, 0.9)
	match i:
		0:
			var p := _p(n, _recta(), SANGRE, Vector3.ZERO, Vector3(0, 0, -55), Vector3(0.55, 0.022, 1), 1.8)
			_trazo(n, p, 0.0, 0.05)
			_gotas(n, Vector3.ZERO, 0.35)
		1:
			for s: float in [-1.0, 1.0]:
				var p := _p(n, _recta(), ACERO, Vector3(s * 0.07, 0, 0), Vector3(0, 0, s * 50), Vector3(0.45, 0.02, 1), 2.2)
				_trazo(n, p, maxf(s, 0.0) * 0.06, 0.04)
			_gotas(n, Vector3.ZERO, 0.3)
		2: # hilos que salen de la herida y tiran hacia vos
			for k in 5:
				var p := _p(n, _cinta("i2", func(t: float) -> Vector2: return Vector2(t, 0.18 * sin(t * PI)), 0.012), SANGRE, Vector3.ZERO, Vector3(k * 72, -68, k * 72), Vector3.ONE * 0.75, 1.6)
				_trazo(n, p, k * 0.025, 0.2, 0.6)
		3: # la aguja queda clavada y gotea veneno
			var p := _cruz(n, _aguja(), ACERO, 0.5, Vector3(0, 0, 0.14))
			_cruz(n, _gota(), VENENO, 0.09, Vector3(0, -0.06, 0), 2.0)
			_humo(n, Vector3(0, 0.15, 0), Vector2(0.12, 0.2))
			n.tracks.append(func(age: float, _d: float) -> void: p.rotation.x = sin(age * 60.0) * 0.12 * maxf(0.0, 1.0 - age * 3.0))
		4: # la línea del cuello se abre y cae la cortina
			var p := _p(n, _recta(), SANGRE, Vector3(0, 0.22, 0), Vector3.ZERO, Vector3(0.9, 0.012, 1), 1.8)
			n.tracks.append(func(age: float, _d: float) -> void: p.scale.y = 0.012 + 0.09 * clampf((age - 0.08) * 6.0, 0.0, 1.0))
			for k in 8:
				var q := _p(n, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 0, -90), Vector3(0.14, 0.06, 1))
				_ir(n, q, Vector3((k - 3.5) * 0.1, 0.2, 0), Vector3((k - 3.5) * 0.12, -0.3 - fposmod(k * 0.23, 0.3), 0), 0.1 + 0.012 * k, 0.4)
		6: # el cuchillo queda clavado temblando
			var p := _grupo(n)
			_cruz(p, _daga(), ACERO, 0.4, Vector3(0, 0, 0.14))
			n.tracks.append(func(age: float, _d: float) -> void: p.rotation = Vector3(0.3 + sin(age * 55.0) * 0.2 * maxf(0.0, 1.0 - age * 2.0), 0.3, 0))
			_gotas(n, Vector3.ZERO, 0.3)
		7: # dos agujeros de colmillo que sangran
			for s: float in [-1.0, 1.0]:
				_p(n, _diente(), SANGRE, Vector3(s * 0.11, 0.2, 0), Vector3.ZERO, Vector3.ONE * 0.3, 1.5)
				var q := _p(n, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 0, -90), Vector3(0.16, 0.09, 1))
				_ir(n, q, Vector3(s * 0.11, 0.0, 0), Vector3(s * 0.11, -0.45, 0), 0.08, 0.6)
			_gotas(n, Vector3.ZERO, 0.8)
		8: # salpicadura negra en puntas
			for k in 9:
				var a := TAU * k / 9.0 + fposmod(k * 0.37, 0.5)
				var p := _p(n, _gota(), SOMBRA, Vector3.ZERO, Vector3(0, 0, rad_to_deg(a) + 180), Vector3(0.001, 0.09, 1))
				var largo := 0.2 + 0.3 * fposmod(k * 0.61, 1.0)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf(age * 9.0, 0.0, 1.0)
					p.scale.x = largo * t
					p.position = Vector3(cos(a), sin(a) - age * age * 0.5, 0) * largo * t * 0.55)
			_humo(n, Vector3.ZERO, Vector2(0.3, 0.3), VENENO, 0.45)
		9: # barra de sombra sobre los ojos
			var p := _p(n, _recta(), SOMBRA, Vector3(0, 0.3, 0), Vector3(0, 0, -6), Vector3(0.7, 0.12, 1))
			_trazo(n, p, 0.0, 0.07)
			_destello(n, Vector3(0.2, 0.3, 0.02), 0.25, 0.08)
		10: # pinchazo y hebra de vapor
			_destello(n, Vector3.ZERO, 0.2)
			var p := _p(n, _cinta("i10", func(t: float) -> Vector2: return Vector2(sin(t * 9.0) * 0.07 * t, t * 0.6), 0.03), VENENO)
			_trazo(n, p, 0.04, 0.4, 0.5)
		11:
			var p := _p(n, _cinta("i11", func(t: float) -> Vector2: return Vector2.from_angle(lerpf(2.7, 0.3, t)) * 0.36 - Vector2(0, 0.2), 0.035), SANGRE, Vector3.ZERO, Vector3(0, 0, -30), Vector3.ONE, 1.8)
			_trazo(n, p, 0.0, 0.09)
			_gotas(n, Vector3(0.15, 0, 0), 0.4)
		12: # un corte vertical que se escurre
			var p := _p(n, _recta(), SANGRE, Vector3(0, 0.1, 0), Vector3(0, 0, -90), Vector3(0.5, 0.05, 1), 1.6)
			_trazo(n, p, 0.0, 0.1)
			var q := _p(n, _reloj(), SANGRE, Vector3.ZERO, Vector3.ZERO, Vector3(0.09, 0.13, 1), 2.0)
			_ir(n, q, Vector3(0, 0.3, 0.02), Vector3(0, -0.45, 0.02), 0.06, 0.6)
		13: # nervios que se sacuden
			var m := _cinta("i13", func(t: float) -> Vector2: return Vector2(t * 0.55, 0.06 * (1.0 if int(t * 9.0) % 2 else -1.0) * (1.0 - t)), 0.014, 9)
			for k in 5:
				var p := _p(n, m, VENENO, Vector3.ZERO, Vector3(0, 0, k * 72 + 20), Vector3.ONE, 2.4)
				n.tracks.append(func(age: float, _d: float) -> void: p.scale.y = 1.0 if int(age * 18.0 + k) % 2 else -1.0)
		14: # estocada limpia: la hoja entra, brilla y cae una sola gota
			_p(n, _daga(), ACERO, Vector3(0, 0.34, 0), Vector3(0, 0, -90), Vector3(0.7, 0.3, 1), 1.5)
			_destello(n, Vector3.ZERO, 0.45, 0.05)
			var q := _p(n, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 0, -90), Vector3(0.14, 0.11, 1))
			_ir(n, q, Vector3.ZERO, Vector3(0, -0.7, 0), 0.25, 0.55)
		16:
			_cruz(n, _aguja(), PALIDO, 0.3, Vector3(0, 0, 0.1))
			_cruz(n, _trebol(), VENENO, 0.12, Vector3(0, 0, 0.24))
			var q := _humo(n, Vector3.ZERO, Vector2(0.16, 0.16))
			n.tracks.append(func(age: float, _d: float) -> void: q.scale = Vector3(0.16 + age * 0.4, 0.16 + age * 0.4, 1))
		17: # las gotas suben como una siega
			for k in 9:
				var q := _p(n, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 0, 90 - (k - 4) * 9), Vector3(0.18, 0.08, 1), 1.6)
				_ir(n, q, Vector3((k - 4) * 0.05, -0.3, 0), Vector3((k - 4) * 0.13, 0.55 - absf(k - 4) * 0.06, 0), 0.01 * k, 0.3)
		18: # el vidrio salta en astillas
			for k in 10:
				var a := TAU * k / 10.0
				var p := _p(n, _diente(), PALIDO, Vector3.ZERO, Vector3(0, 0, k * 57), Vector3.ONE * 0.12, 1.5)
				_ir(n, p, Vector3.ZERO, Vector3(cos(a), sin(a), 0.2) * 0.45, 0.0, 0.25)
			_humo(n, Vector3.ZERO, Vector2(0.4, 0.4))
		19: # queda una rendija negra mirando
			var p := _p(n, _cinta("i19", func(t: float) -> Vector2: return Vector2(t - 0.5, 0.12 * sin(t * PI)), 0.12), SOMBRA, Vector3.ZERO, Vector3(0, 0, -20), Vector3.ONE * 0.8)
			_trazo(n, p, 0.0, 0.08)
			var q := _p(n, _aguja(), PALIDO, Vector3(0, 0.09, 0.02), Vector3(0, 0, -20), Vector3(0.5, 0.35, 1), 2.0)
			n.tracks.append(func(age: float, _d: float) -> void: q.visible = age > 0.12 and int(age * 9.0) % 3 != 0)
		20: # dos tajitos paralelos que se ensanchan
			for k in 2:
				var p := _p(n, _recta(), SANGRE, Vector3(0, 0.08 - k * 0.18, 0), Vector3(0, 0, 22), Vector3(0.5, 0.008, 1), 1.8)
				n.tracks.append(func(age: float, _d: float) -> void: p.scale.y = 0.008 + 0.06 * clampf((age - k * 0.1) * 4.0, 0.0, 1.0))
			_gotas(n, Vector3.ZERO, 0.6, 0.12)
		21: # marca en V del rebote
			for s: float in [-1.0, 1.0]:
				var p := _p(n, _recta(), ACERO, Vector3(s * 0.14, 0.12, 0), Vector3(0, 0, s * 55), Vector3(0.45, 0.026, 1), 2.4)
				_trazo(n, p, 0.0, 0.05)
			VfxParticles.add(n, &"sparks", &"fisico", 0.6, 0.02, 0.35, true, Vector3.ZERO, {"dir": Vector3.BACK, "spread": 45.0})
		22: # tributo: las gotas suben en columna y se van hacia vos
			for k in 8:
				var q := _p(n, _gota(), SANGRE, Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * 0.11, 1.6)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf((age - k * 0.045) * 2.4, 0.0, 1.0)
					q.visible = t > 0.0 and t < 1.0
					q.position = Vector3(sin(k * 2.4) * 0.12 * (1.0 - t), sin(t * PI) * 0.5, t * t * 1.6))
		23: # púas de acero que prenden el cuerpo
			for k in 3:
				_cruz(n, _tridente(), ACERO, 0.28, Vector3((k - 1) * 0.14, (k % 2) * 0.12 - 0.06, 0.06))
			var p := _p(n, _recta(), SOMBRA, Vector3(0, -0.02, 0.1), Vector3(0, 0, 14), Vector3(0.6, 0.03, 1))
			_trazo(n, p, 0.03, 0.12)
		24: # tres chorros que bombean a compás
			var m := _cinta("i24", func(t: float) -> Vector2: return Vector2(t * 0.6, 1.2 * t * (0.55 - t)), 0.045)
			for k in 3:
				var p := _p(n, m, SANGRE, Vector3.ZERO, Vector3(0, k * 50 - 50, 40 - k * 12), Vector3.ONE * (1.0 - k * 0.18), 1.5)
				_trazo(n, p, k * 0.22, 0.16, 0.6)
		25: # la marca de la viuda, roja sobre verde
			_p(n, _reloj(), VENENO, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.36)
			var q := _p(n, _reloj(), SANGRE, Vector3(0, 0, 0.02), Vector3.ZERO, Vector3.ONE * 0.24, 1.6)
			n.tracks.append(func(age: float, _d: float) -> void: q.rotation.z = age * 2.0)
			_humo(n, Vector3(0, 0.12, 0), Vector2(0.2, 0.3), VENENO, 0.45)
		26: # agujas clavadas desde arriba
			for k in 6:
				var p := _p(n, _aguja(), ACERO, Vector3.ZERO, Vector3(0, 0, -90 + (k - 2.5) * 7), Vector3(0.5, 0.7, 1), 1.7)
				var at := Vector3((k - 2.5) * 0.11, 0.1 + (k % 2) * 0.08, fposmod(k * 0.07, 0.1))
				_ir(n, p, at + Vector3(0, 0.9, 0), at, k * 0.022, 0.08)
		27: # un último vaho y la línea que lo cierra
			var q := _humo(n, Vector3.ZERO, Vector2(0.14, 0.2), PALIDO, 0.8)
			_ir(n, q, Vector3(0, 0.2, 0), Vector3(0, 0.95, 0), 0.0, 0.8)
			var p := _p(n, _recta(), ACERO, Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(0.7, 0.01, 1), 2.2)
			n.tracks.append(func(age: float, _d: float) -> void: p.scale.x = 0.7 * maxf(0.0, 1.0 - age * 2.5))
		28: # zarcillos de miasma que se abren
			for k in 5:
				var a := TAU * k / 5.0
				var q := _humo(n, Vector3.ZERO, Vector2(0.13, 0.26))
				_ir(n, q, Vector3.ZERO, Vector3(cos(a), sin(a) * 0.6, sin(a * 2.0) * 0.3) * 0.5, 0.0, 0.6)
		29: # cuatro rayas y la tachadura
			for k in 4:
				var p := _p(n, _recta(), ACERO, Vector3((k - 1.5) * 0.14, 0, 0), Vector3(0, 0, -86), Vector3(0.45, 0.018, 1), 2.0)
				_trazo(n, p, k * 0.035, 0.04)
			var t := _p(n, _recta(), SANGRE, Vector3(0, 0, 0.02), Vector3(0, 0, 28), Vector3(0.75, 0.04, 1), 1.8)
			_trazo(n, t, 0.17, 0.06)
		_:
			return n
	_extra(n, spec, Vector3.ZERO)
	return n

# ---------------- charcos (veneno que persiste) ----------------

static func _mancha(clave: String, puntas: int, hondo: float) -> Mesh:
	var pts := []
	for k in puntas * 2:
		var a := TAU * k / (puntas * 2.0)
		pts.append(Vector2.from_angle(a) * ((1.0 if k % 2 == 0 else hondo) - 0.18 * fposmod(k * 0.43, 1.0)))
	return _poli(clave, pts)

static func zona(i: int, spec: SpellSpec) -> VfxNode:
	if not i in [3, 8, 13, 18, 23, 28]:
		return null
	var n := Firma.nodo(spec, 0.5)
	var r := maxf(spec.radius, 0.5)
	var suelo := Vector3(-90, 0, 0)
	match i:
		3: # agujas clavadas, cada una con su hilo de vapor
			_p(n, _mancha("z3", 7, 0.5), VENENO, Vector3(0, 0.02, 0), suelo, Vector3(r, r, 1), 0.6)
			for k in 9:
				var a := k * 2.4
				var at := Vector3(cos(a), 0, sin(a)) * r * sqrt((k + 0.5) / 9.0) * 0.9
				_p(n, _aguja(), ACERO, at + Vector3(0, 0.2, 0), Vector3(0, k * 40, 90 + (k % 3 - 1) * 14), Vector3(0.45, 0.7, 1), 1.6)
				if k % 3 == 0:
					_humo(n, at + Vector3(0, 0.4, 0), Vector2(0.14, 0.4), VENENO, 0.5)
		8: # charco negro que escupe gotas
			_p(n, _mancha("z8", 11, 0.72), SOMBRA, Vector3(0, 0.02, 0), suelo, Vector3(r, r, 1))
			_p(n, _mancha("z8b", 8, 0.55), [VENENO[1], SOMBRA[0]], Vector3(0, 0.03, 0), suelo, Vector3(r * 0.55, r * 0.55, 1))
			for k in 6:
				var q := _p(n, _gota(), SOMBRA, Vector3.ZERO, Vector3(0, 0, 90), Vector3.ONE * 0.16)
				var at := Vector3(cos(k * 2.1), 0, sin(k * 2.1)) * r * (0.25 + 0.1 * k)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := fposmod(age * 1.4 + k * 0.31, 1.0)
					q.position = at + Vector3(0, sin(t * PI) * 0.35, 0)
					q.scale = Vector3.ONE * (0.18 * (1.0 - t) + 0.02))
		13: # nervaduras que se crispan por el piso
			var m := _cinta("z13", func(t: float) -> Vector2: return Vector2(t, 0.1 * (1.0 if int(t * 8.0) % 2 else -1.0) * t * (1.0 - t) * 3.0), 0.035, 8)
			for k in 7:
				var piv := _grupo(n)
				piv.rotation.y = TAU * k / 7.0
				var p := _p(piv, m, VENENO, Vector3(0, 0.04, 0), suelo, Vector3(r, r, 1), 1.8)
				n.tracks.append(func(age: float, _d: float) -> void: p.scale.y = r if int(age * 7.0 + k * 1.7) % 3 else -r)
		18: # umbelas de cicuta: tallos con flor de gotas, y la nube
			for k in 7:
				var at := Vector3(cos(k * 2.4), 0, sin(k * 2.4)) * r * sqrt(k / 7.0) * 0.85
				var alto := 0.55 + 0.3 * fposmod(k * 0.53, 1.0)
				_p(n, _recta(), VENENO, at + Vector3(0, alto * 0.5, 0), Vector3(0, k * 40, 90), Vector3(alto, 0.02, 1))
				for j in 5:
					_p(n, _gota(), PALIDO, at + Vector3((j - 2) * 0.08, alto + 0.06 - absf(j - 2) * 0.03, 0), Vector3(0, 0, 90 - (j - 2) * 25), Vector3.ONE * 0.08)
				_humo(n, at + Vector3(0, alto + 0.15, 0), Vector2(r * 0.3, r * 0.26), VENENO, 0.6)
		23: # hileras de púas que brotan una tras otra
			var m := _diente()
			for k in 18:
				var x := (k % 6 - 2.5) / 3.0 + (k / 6) % 2 * 0.14
				var z := (k / 6 - 1) * 0.55
				var p := _p(n, m, ACERO, Vector3(x * r, 0, z * r), Vector3(180, k * 20, 0), Vector3.ONE * 0.001, 1.4)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf((age - (k / 6) * 0.14) * 9.0, 0.0, 1.0)
					p.scale = Vector3.ONE * maxf(0.001, 0.55 * t))
		28: # culebras de miasma que reptan en redondo
			var m := _cinta("z28", func(t: float) -> Vector2: return Vector2.from_angle(t * 2.6) * (1.0 + 0.14 * sin(t * 17.0)), 0.09, 40)
			for k in 4:
				var piv := _grupo(n)
				var rr := r * (0.35 + 0.2 * k)
				_p(piv, m, VENENO, Vector3(0, 0.05 + 0.02 * k, 0), suelo, Vector3(rr, rr, 1), 0.9)
				_humo(piv, Vector3(rr, 0.3, 0), Vector2(0.45, 0.35), VENENO, 0.55)
				n.tracks.append(func(age: float, _d: float) -> void: piv.rotation.y = age * (1.3 if k % 2 else -1.0) + k)
	for k in spec.mastery:
		_p(n, _reloj(), SANGRE, Vector3(cos(k * 2.1) * r * 0.4, 0.05, sin(k * 2.1) * r * 0.4), suelo, Vector3.ONE * 0.2)
	return n

# ---------------- sigilo ----------------

## Solo Paso de la víbora y Retirada fugaz: la sombra corta que queda donde estabas.
static func pulso(i: int, spec: SpellSpec, pos: Vector3, _radio: float) -> VfxNode:
	if not i in [5, 15]:
		return null
	var n := Firma.nuevo(spec, Firma.piso(pos), 0.6, 0.4)
	if i == 5:
		for k in 3:
			var p := _p(n, _recta(), SOMBRA, Vector3(0, 0.05 + 0.02 * k, 0), Vector3(-90, k * 60, 0), Vector3(1.6, 0.11, 1))
			_trazo(n, p, k * 0.05, 0.12)
	else:
		_p(n, _mancha("u15", 6, 0.3), SOMBRA, Vector3(0, 0.03, 0), Vector3(-90, 0, 0), Vector3(0.8, 0.8, 1))
	return n

static func estallido(_i: int, _spec: SpellSpec, _pos: Vector3, _radio: float) -> VfxNode:
	return null

static func escudo(_i: int, _spec: SpellSpec) -> VfxNode:
	return null

static func golpe_escudo(_i: int, _spec: SpellSpec, _pos: Vector3) -> VfxNode:
	return null

static func rotura(_i: int, _spec: SpellSpec, _pos: Vector3) -> VfxNode:
	return null

static func rayo(_i: int, _spec: SpellSpec, _desde: Vector3, _hasta: Vector3) -> VfxNode:
	return null

static func haz(_i: int, _spec: SpellSpec) -> VfxNode:
	return null

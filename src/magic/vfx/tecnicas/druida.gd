extends RefCounted
## Firmas del Druida: todo crece. Raíces, corteza, pétalos, esporas, zarpas y savia verde y ámbar.
## Índices = SpellFactory.Kit.SKILLS["Druida"]; el patrón de lanzamiento es i % 5 salvo nada: proyectil,
## brote (cura), corteza (escudo), arboleda (zona) y rugido (nova).

const CORTEZA := Color("5a3a1c")
const RAMA := Color("7a5a30")
const PIEDRA := Color("6b6152")
const HUESO := Color("e8dcb0")
const HOJA := Color("4f9a2c")
const BROTE := Color("9ed94a")
const MUSGO := Color("3f6e24")
const VERDE := Color("76dc60")
const AMBAR := Color("ffb02e")
const BLANCO := Color("f6f4e2")
const ROSA := Color("ff8fc0")
const VIOLETA := Color("b45ad8")
const TOXICO := Color("a6e02a")
const HIELO := Color("a8e6ff")

## [malla, movimiento, material] de cada técnica: el par malla|movimiento no se repite.
const HUELLAS := [
	["semilla_espinosa", "gira_y_enraiza", "madera"], ["helices_de_savia", "sube_en_espiral", "savia"],
	["placas_de_corteza", "trepan_del_suelo", "madera"], ["raices_bajas", "reptan_radiales", "madera"],
	["huellas_de_oso", "pisan_hacia_afuera", "savia"], ["espina_dentada", "clava_y_gotea", "madera"],
	["tres_brotes", "empujan_y_abren", "hoja"], ["hojas_de_roble", "anillos_contrarios", "hoja"],
	["canas_espinosas", "arcos_que_tiemblan", "madera"], ["cornamentas", "barren_el_aro", "madera"],
	["samaras_gemelas", "doble_helice", "hoja"], ["nenufar", "abre_plano_y_vuela", "hoja"],
	["matas_de_musgo", "cuelgan_y_respiran", "madera"], ["abedules_y_rayos", "se_alzan_al_alba", "savia"],
	["lobos_de_hojas", "saltan_en_manada", "savia"], ["aguijon_alado", "vibra_recto", "savia"],
	["flor_hexagonal", "abre_y_escarcha", "hoja"], ["zarzas_en_aro", "giran_trenzadas", "madera"],
	["hongos", "brotan_y_laten", "madera"], ["surcos_de_garra", "rasgan_en_secuencia", "savia"],
	["cardo_penachos", "rueda_y_se_deshace", "hoja"], ["capullo", "se_raja_y_despliega", "madera"],
	["contrafuertes", "arquean_y_anclan", "madera"], ["pradera", "ondea_al_viento", "hoja"],
	["carambanos", "espiral_de_ventisca", "savia"], ["haz_de_puas", "llueven_clavadas", "madera"],
	["alfombra_de_flores", "estallan_en_espiral", "hoja"], ["guardian_cornudo", "vela_detras", "madera"],
	["jaula_de_raices", "cierra_en_cupula", "madera"], ["losas_y_raices", "olas_que_levantan", "madera"],
]

## [mano, prep pos, prep rot, remate pos, remate rot, cuerpo, dedos]
const GESTOS := [
	["r", Vector3(0.28, -0.08, -0.36), Vector3(26, 16, 34), Vector3(0.12, -0.2, -0.68), Vector3(-30, 4, 10), 0.2, &"agarre"],
	["l", Vector3(0.18, -0.36, -0.42), Vector3(-40, 10, 60), Vector3(0.14, -0.04, -0.46), Vector3(46, 0, 30), 0.0, &"abierta"],
	["ambas", Vector3(0.24, -0.38, -0.45), Vector3(-20, 30, 10), Vector3(0.3, -0.1, -0.44), Vector3(34, -10, -30), 0.0, &"abierta"],
	["pie", Vector3(0.2, -0.04, -0.4), Vector3(60, 10, 20), Vector3(0.14, -0.4, -0.58), Vector3(-70, 0, 14), -0.2, &"agarre"],
	["ambas", Vector3(0.36, -0.06, -0.34), Vector3(40, 40, 50), Vector3(0.12, -0.28, -0.6), Vector3(-44, 6, 18), 0.0, &"abierta"],
	["r", Vector3(0.34, -0.22, -0.3), Vector3(-6, 44, 16), Vector3(0.06, -0.14, -0.74), Vector3(-78, -4, 0), 0.34, &"apunta"],
	["l", Vector3(0.22, -0.42, -0.5), Vector3(10, 0, 80), Vector3(0.2, -0.18, -0.54), Vector3(-10, 0, -20), 0.0, &"abierta"],
	["ambas", Vector3(0.06, -0.24, -0.38), Vector3(20, 56, 60), Vector3(0.36, -0.2, -0.48), Vector3(0, -30, -10), 0.0, &"agarre"],
	["r", Vector3(0.38, -0.3, -0.46), Vector3(-10, 60, 80), Vector3(-0.08, -0.26, -0.56), Vector3(-10, -50, -40), 0.5, &"agarre"],
	["ambas", Vector3(0.08, -0.16, -0.34), Vector3(0, 60, 30), Vector3(0.42, -0.12, -0.52), Vector3(-20, -20, 40), 0.0, &"abierta"],
	["r", Vector3(0.1, -0.06, -0.4), Vector3(10, -30, -50), Vector3(0.3, -0.2, -0.64), Vector3(-20, 30, 70), -0.3, &"abierta"],
	["l", Vector3(0.04, -0.14, -0.4), Vector3(0, 0, 90), Vector3(0.34, -0.1, -0.5), Vector3(20, 40, -10), 0.1, &"abierta"],
	["l", Vector3(0.32, 0.0, -0.4), Vector3(70, 0, 0), Vector3(0.26, -0.3, -0.44), Vector3(10, 0, 40), 0.0, &"relajada"],
	["r", Vector3(0.2, -0.34, -0.48), Vector3(-30, 0, 20), Vector3(0.18, 0.08, -0.48), Vector3(14, 0, 4), 0.0, &"agarre"],
	["r", Vector3(0.14, 0.02, -0.36), Vector3(56, -10, 30), Vector3(0.24, -0.06, -0.62), Vector3(-50, 20, 0), 0.28, &"agarre"],
	["r", Vector3(0.24, -0.14, -0.32), Vector3(-80, 0, 40), Vector3(0.16, -0.16, -0.72), Vector3(-88, 0, -30), 0.12, &"apunta"],
	["l", Vector3(0.12, -0.26, -0.44), Vector3(0, -40, 20), Vector3(0.16, -0.12, -0.6), Vector3(50, 40, 10), 0.0, &"abierta"],
	["ambas", Vector3(0.14, -0.14, -0.36), Vector3(0, 0, -30), Vector3(0.34, -0.26, -0.5), Vector3(-10, 0, 46), 0.0, &"agarre"],
	["r", Vector3(0.3, -0.04, -0.42), Vector3(40, 30, -20), Vector3(0.2, -0.36, -0.5), Vector3(-60, -20, 20), 0.2, &"agarre"],
	["r", Vector3(0.38, 0.04, -0.36), Vector3(20, 40, 70), Vector3(-0.04, -0.34, -0.54), Vector3(-60, -30, -20), 0.6, &"abierta"],
	["r", Vector3(0.26, -0.4, -0.38), Vector3(-50, 0, 0), Vector3(0.14, -0.06, -0.66), Vector3(-10, 0, 56), 0.16, &"agarre"],
	["ambas", Vector3(0.05, -0.34, -0.46), Vector3(-30, 40, 40), Vector3(0.3, 0.06, -0.46), Vector3(50, -10, -20), 0.0, &"abierta"],
	["ambas", Vector3(0.3, -0.42, -0.4), Vector3(-60, 10, 0), Vector3(0.22, -0.3, -0.56), Vector3(-30, 40, -40), 0.0, &"agarre"],
	["l", Vector3(0.0, -0.22, -0.48), Vector3(-10, 50, 70), Vector3(0.4, -0.18, -0.46), Vector3(-10, -40, 40), -0.4, &"relajada"],
	["r", Vector3(0.18, 0.1, -0.4), Vector3(30, 0, -40), Vector3(0.28, -0.14, -0.56), Vector3(-30, 60, 30), 0.4, &"agarre"],
	["r", Vector3(0.3, 0.06, -0.3), Vector3(64, 20, 10), Vector3(0.18, -0.06, -0.7), Vector3(-60, 0, 20), 0.24, &"abierta"],
	["ambas", Vector3(0.1, -0.3, -0.38), Vector3(20, 30, 0), Vector3(0.4, 0.02, -0.5), Vector3(0, -40, 60), 0.0, &"abierta"],
	["r", Vector3(0.26, -0.2, -0.42), Vector3(0, 0, 0), Vector3(0.2, 0.04, -0.5), Vector3(0, 0, -20), 0.0, &"agarre"],
	["ambas", Vector3(0.38, -0.14, -0.46), Vector3(0, 30, 60), Vector3(0.1, -0.2, -0.52), Vector3(10, 40, -30), 0.0, &"agarre"],
	["ambas", Vector3(0.22, -0.44, -0.44), Vector3(-70, 0, 30), Vector3(0.26, 0.04, -0.42), Vector3(30, 0, 10), 0.0, &"agarre"],
]

static func huella(i: int) -> String:
	return "%s|%s|%s" % HUELLAS[i] if i >= 0 and i < HUELLAS.size() else ""

static func materiales() -> Array[Material]:
	return [_mad(), _hoj(), _sav()]

static func gesto(i: int, _spec: SpellSpec) -> Dictionary:
	var g: Array = GESTOS[i]
	var mid: Vector3 = (g[3] as Vector3) + Vector3(0.02, -0.04, 0.05)
	return Firma.armar_gesto(g[0], [g[1], g[2]], [g[3], g[4]], [mid, (g[4] as Vector3) * 0.8], Vector3(0, g[5], 0), g[6])

static func _mad() -> ShaderMaterial:
	return VfxLib.mat("firma_druida_madera")

static func _hoj() -> ShaderMaterial:
	return VfxLib.mat("firma_druida_hoja")

static func _sav() -> ShaderMaterial:
	return VfxLib.mat("firma_druida_savia")

# ---------------- mallas (una vez y en caché) ----------------

static func _malla(k: String) -> Mesh:
	return Firma.malla("druida_" + k, _armar.bind(k))

static func _armar(k: String) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	match k:
		"raiz": # torcida, de la base (0) a la punta (1)
			_tubo(st, func(t: float) -> Vector3: return Vector3(sin(t * 5.0) * 0.09 * t, t, cos(t * 4.0) * 0.07 * t), 0.09, 0.008)
		"arco": # caña en arco, de pie a pie, con púas
			var f := func(t: float) -> Vector3: return Vector3(cos(PI * t) * 0.5, sin(PI * t), sin(t * 9.0) * 0.05)
			_tubo(st, f, 0.045, 0.025)
			for j in 7:
				var t := 0.1 + j * 0.13
				var p: Vector3 = f.call(t)
				_espina(st, p, p + Vector3(cos(j * 2.4), sin(j * 2.4) * 0.6 + 0.4, sin(j * 1.7)).normalized() * 0.17, 0.022, t)
		"espina": # dardo dentado, punta en -Z
			_espina(st, Vector3(0, 0, 0.55), Vector3(0, 0, -0.65), 0.07, 0.0)
			for j in 5:
				var a := j * 2.5
				var p := Vector3(cos(a) * 0.04, sin(a) * 0.04, 0.35 - j * 0.18)
				_espina(st, p, p + Vector3(cos(a) * 0.13, sin(a) * 0.13, 0.14), 0.022, 0.2)
		"cono": # púa simple a lo largo de +Y
			_espina(st, Vector3.ZERO, Vector3.UP, 0.12, 0.0)
		"erizo": # semilla rodeada de púas
			_bola(st, Vector3.ZERO, Vector3(0.6, 0.6, 0.8), 0.18)
			for j in 16:
				var y := 1.0 - (j + 0.5) / 8.0
				var d := Vector3(cos(j * 2.4) * sqrt(1.0 - y * y), y, sin(j * 2.4) * sqrt(1.0 - y * y))
				_espina(st, d * 0.5, d * 1.25, 0.11, 0.0)
		"bola":
			_bola(st, Vector3.ZERO, Vector3.ONE, 0.22)
		"placa": # corteza curva, frente hacia -Z
			for x in 6:
				for y in 4:
					var v: Array[Vector3] = []
					var uv: Array[Vector2] = []
					for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
						var u := (x + c.x) / 6.0
						var w := (y + c.y) / 4.0
						var a := (u - 0.5) * 1.3
						var borde := 0.08 * sin(u * 17.0 + w * 3.0)
						v.append(Vector3(sin(a), w - 0.5 + borde * absf(w - 0.5) * 2.0, 1.0 - cos(a) + 0.04 * sin(u * 25.0)))
						uv.append(Vector2(u, w))
					_cara(st, v, uv)
		"losa": # bloque irregular con la base en y=0
			var bajo: Array[Vector3] = []
			var alto: Array[Vector3] = []
			for j in 5:
				var a := TAU * j / 5.0
				var r := 1.0 + 0.3 * sin(j * 4.7)
				bajo.append(Vector3(cos(a) * r, 0, sin(a) * r))
				alto.append(Vector3(cos(a) * r * 0.7, 0.55 + 0.25 * sin(j * 2.9), sin(a) * r * 0.7))
			for j in 5:
				var n := (j + 1) % 5
				_cara(st, [bajo[j], bajo[n], alto[n], alto[j]], [Vector2.ZERO, Vector2(1, 0), Vector2(1, 0.9), Vector2(0, 0.9)])
				_cara(st, [alto[j], alto[n], Vector3(0, 0.75, 0), Vector3(0, 0.75, 0)], [Vector2(0, 0.9), Vector2(1, 0.9), Vector2(1, 1), Vector2(0, 1)])
		"asta": # cornamenta con tres puntas
			var tronco := func(t: float) -> Vector3: return Vector3(sin(t * 2.2) * 0.45, t, -sin(t * 3.0) * 0.12)
			_tubo(st, tronco, 0.09, 0.012)
			for j in 3:
				var t := 0.28 + j * 0.24
				var p: Vector3 = tronco.call(t)
				_espina(st, p, p + Vector3(-0.2 + 0.05 * j, 0.34 - 0.05 * j, -0.12), 0.045, t)
		"hongo": # pie y sombrero, base en y=0
			_tubo(st, func(t: float) -> Vector3: return Vector3(sin(t * 3.0) * 0.06, t * 0.75, 0), 0.13, 0.09)
			_bola(st, Vector3(0.0, 0.75, 0), Vector3(0.55, 0.28, 0.55), 0.06)
		"trenza": # aro de dos zarzas trenzadas en el plano XZ
			for h in 2:
				var f := func(t: float) -> Vector3:
					var a := TAU * t
					var r := 1.0 + 0.07 * cos(a * 7.0 + h * PI)
					return Vector3(cos(a) * r, 0.07 * sin(a * 7.0 + h * PI), sin(a) * r)
				_tubo(st, f, 0.03, 0.03, 48)
				for j in 14:
					var t := (j + h * 0.5) / 14.0
					var p: Vector3 = f.call(t)
					_espina(st, p, p * 1.14 + Vector3(0, 0.12 * sin(j * 2.2), 0), 0.02, t)
		"hoja": # de la base (0) a la punta (+Y)
			_lamina(st, 0.32, 1.0, 0.18)
		"petalo": # ancho y acucharado
			_lamina(st, 0.55, 1.0, 0.45)
		"brizna":
			_lamina(st, 0.07, 1.0, 0.3)
		"zarpa": # media luna afilada en el plano XZ, punta hacia -Z
			for j in 12:
				var v: Array[Vector3] = []
				var uv: Array[Vector2] = []
				for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					var t := (j + c.y) / 12.0
					var ancho := 0.13 * sin(PI * clampf(t * 0.92 + 0.04, 0.0, 1.0))
					v.append(Vector3(0.22 * sin(PI * t) + (c.x - 0.5) * ancho, 0.0, 0.5 - t))
					uv.append(Vector2(c.x, t))
				_cara(st, v, uv)
		"pata": # huella de oso: almohadilla, cuatro dedos y sus garras
			_disco(st, Vector3(0, 0, 0.18), 0.42, 0.32)
			for j in 4:
				var x := -0.45 + j * 0.3
				var z := -0.3 - 0.14 * (1.0 if j in [1, 2] else 0.0)
				_disco(st, Vector3(x, 0, z), 0.13, 0.16)
				_cara(st, [Vector3(x - 0.04, 0, z - 0.2), Vector3(x + 0.04, 0, z - 0.2), Vector3(x, 0, z - 0.52), Vector3(x, 0, z - 0.52)],
					[Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		"lobo": # silueta de lado corriendo hacia -Z
			var p := PackedVector2Array([Vector2(-0.95, 0.55), Vector2(-0.72, 0.68), Vector2(-0.62, 0.92), Vector2(-0.52, 0.7), Vector2(-0.3, 0.66),
				Vector2(0.3, 0.62), Vector2(0.62, 0.7), Vector2(1.0, 0.92), Vector2(0.72, 0.5), Vector2(0.62, 0.3), Vector2(0.9, 0.02),
				Vector2(0.7, 0.04), Vector2(0.42, 0.32), Vector2(-0.12, 0.34), Vector2(-0.6, 0.0), Vector2(-0.72, 0.02), Vector2(-0.45, 0.4), Vector2(-0.68, 0.48)])
			var tri := Geometry2D.triangulate_polygon(p)
			for j in tri:
				st.set_uv(Vector2(p[j].x * 0.5 + 0.5, p[j].y))
				st.add_vertex(Vector3(0, p[j].y, p[j].x))
	st.generate_normals()
	return st.commit()

static func _cara(st: SurfaceTool, v: Array, uv: Array) -> void:
	for j: int in [0, 1, 2, 0, 2, 3]:
		st.set_uv(uv[j])
		st.add_vertex(v[j])

static func _tubo(st: SurfaceTool, f: Callable, r0: float, r1: float, tramos := 16) -> void:
	var anillos: Array[PackedVector3Array] = []
	for k in tramos + 1:
		var t := float(k) / tramos
		var p: Vector3 = f.call(t)
		var d: Vector3 = ((f.call(minf(1.0, t + 0.01)) as Vector3) - (f.call(maxf(0.0, t - 0.01)) as Vector3)).normalized()
		var x := d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.UP).normalized()
		var y := x.cross(d)
		var ring := PackedVector3Array()
		for s in 6:
			var a := TAU * s / 6.0
			ring.append(p + (x * cos(a) + y * sin(a)) * lerpf(r0, r1, t))
		anillos.append(ring)
	for k in tramos:
		for s in 6:
			var n := (s + 1) % 6
			_cara(st, [anillos[k][s], anillos[k][n], anillos[k + 1][n], anillos[k + 1][s]],
				[Vector2(s / 6.0, float(k) / tramos), Vector2((s + 1) / 6.0, float(k) / tramos),
				Vector2((s + 1) / 6.0, float(k + 1) / tramos), Vector2(s / 6.0, float(k + 1) / tramos)])

static func _espina(st: SurfaceTool, a: Vector3, b: Vector3, r: float, v: float) -> void:
	var d := (b - a).normalized()
	var x := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := x.cross(d)
	for s in 5:
		var p := a + (x * cos(TAU * s / 5.0) + y * sin(TAU * s / 5.0)) * r
		var q := a + (x * cos(TAU * (s + 1) / 5.0) + y * sin(TAU * (s + 1) / 5.0)) * r
		for par: Array in [[p, Vector2(s / 5.0, v)], [q, Vector2((s + 1) / 5.0, v)], [b, Vector2(0.5, minf(1.0, v + 0.2))]]:
			st.set_uv(par[1])
			st.add_vertex(par[0])

static func _bola(st: SurfaceTool, centro: Vector3, radio: Vector3, bulto: float) -> void:
	var p := func(i: int, j: int) -> Vector3:
		var a := TAU * (i % 10) / 10.0
		var b := PI * j / 7.0
		var k := 1.0 + bulto * sin(a * 3.0 + j * 2.0) * sin(b)
		return centro + Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b)) * radio * k
	for i in 10:
		for j in 7:
			_cara(st, [p.call(i, j), p.call(i + 1, j), p.call(i + 1, j + 1), p.call(i, j + 1)],
				[Vector2(i / 10.0, j / 7.0), Vector2((i + 1) / 10.0, j / 7.0), Vector2((i + 1) / 10.0, (j + 1) / 7.0), Vector2(i / 10.0, (j + 1) / 7.0)])

static func _lamina(st: SurfaceTool, ancho: float, largo: float, curva: float) -> void:
	for x in 4:
		for y in 6:
			var v: Array[Vector3] = []
			var uv: Array[Vector2] = []
			for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var u := (x + c.x) / 4.0
				var w := (y + c.y) / 6.0
				var lado := (u - 0.5) * 2.0
				v.append(Vector3(lado * ancho * 0.5, w * largo, curva * (w * w - 0.6 * lado * lado * sin(PI * w))))
				uv.append(Vector2(u, w))
			_cara(st, v, uv)

static func _disco(st: SurfaceTool, c: Vector3, rx: float, rz: float) -> void:
	for s in 10:
		var a := TAU * s / 10.0
		var b := TAU * (s + 1) / 10.0
		for par: Array in [[c, Vector2(0.5, 0.5)], [c + Vector3(cos(a) * rx, 0, sin(a) * rz), Vector2(0, 1)], [c + Vector3(cos(b) * rx, 0, sin(b) * rz), Vector2(1, 1)]]:
			st.set_uv(par[1])
			st.add_vertex(par[0])

# ---------------- ayudas ----------------

## Una pieza: malla, color, posición, hacia dónde apunta su +Y y escala.
static func _p(padre: Node3D, malla: String, material: Material, color: Color, pos := Vector3.ZERO,
		eje := Vector3.UP, escala := Vector3.ONE, giro := 0.0) -> MeshInstance3D:
	return Firma.pieza(padre, _malla(malla), material,
		Transform3D(VfxElements.aim(eje, giro) * Basis.from_scale(escala), pos), {&"tinte": color})

## Brota de la nada con un rebote, a los `espera` segundos.
static func _brota(n: VfxNode, mi: Node3D, espera: float, dura := 0.22) -> void:
	var full := mi.basis
	var listo := [false] # al terminar suelta la pieza: otra animación puede moverla
	mi.basis = full * Basis.from_scale(Vector3.ONE * 0.001)
	n.tracks.append(func(age: float, _d: float) -> void:
		if listo[0]:
			return
		var t := clampf((age - espera) / dura, 0.001, 1.0)
		var k := 1.0 + 2.4 * pow(t - 1.0, 3.0) + 1.4 * pow(t - 1.0, 2.0)
		mi.basis = full * Basis.from_scale(Vector3.ONE * maxf(0.001, k))
		listo[0] = t >= 1.0)

## La savia sube por la pieza (madera o savia).
static func _trepa(n: VfxNode, mi: MeshInstance3D, espera: float, dura: float) -> void:
	mi.set_instance_shader_parameter(&"crecer", 0.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		mi.set_instance_shader_parameter(&"crecer", clampf((age - espera) / dura, 0.0, 1.0)))

## Sale volando desde donde está, con gravedad y giro. Se llama ANTES de _brota (guarda el tamaño entero).
static func _vuela(n: VfxNode, mi: Node3D, vel: Vector3, grav: float, vueltas: float, espera := 0.0) -> void:
	var p0 := mi.position
	var b0 := mi.basis
	var eje := Vector3(vel.z, 0.4, -vel.x).normalized()
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := maxf(0.0, age - espera)
		mi.position = p0 + vel * t + Vector3.DOWN * grav * t * t * 0.5
		if t > 0.0 and vueltas != 0.0:
			mi.basis = Basis(eje, vueltas * t) * b0)

static func _dir(a: float, y := 0.0) -> Vector3:
	return Vector3(cos(a), y, sin(a))

# ---------------- carga (hijo de la mano o del piso) ----------------

static func carga(i: int, spec: SpellSpec, ancla: Node3D) -> VfxNode:
	var n := Firma.nodo(spec, 0.15)
	ancla.add_child(n)
	var eje := Node3D.new()
	n.add_child(eje)
	var m := _mad()
	var h := _hoj()
	var s := _sav()
	match i:
		0: # la semilla se hincha y le salen púas
			_p(eje, "erizo", m, RAMA, Vector3(0, 0.02, 0), Vector3.UP, Vector3.ONE * 0.04)
		1: # gotas de savia que rodean la muñeca
			for j in 4:
				_p(eje, "bola", s, AMBAR, _dir(TAU * j / 4.0) * 0.07 + Vector3(0, 0.025 * j - 0.03, 0), Vector3.UP, Vector3(0.012, 0.022, 0.012))
		2: # placas de corteza que trepan por el arma
			for j in 4:
				_brota(n, _p(eje, "placa", m, CORTEZA, _dir(j * 1.7) * 0.035 + Vector3(0, j * 0.07 - 0.05, 0), Vector3.UP, Vector3.ONE * 0.055, j * 1.7 + PI), j * 0.12)
		3: # raíces que asoman del piso donde va a caer
			for j in 6:
				_trepa(n, _p(eje, "raiz", m, CORTEZA, _dir(TAU * j / 6.0) * 0.35, _dir(TAU * j / 6.0, 1.1), Vector3.ONE * 0.45), j * 0.07, 0.5)
		4: # tres zarpas ámbar sobre cada puño
			for j in 3:
				_brota(n, _p(eje, "zarpa", s, AMBAR, Vector3((j - 1) * 0.035, 0.05, -0.04), Vector3(0, 0.4, -1), Vector3.ONE * 0.12), j * 0.06)
		5: # una espina que se alarga con su gota
			var e := _p(eje, "cono", m, CORTEZA, Vector3.ZERO, Vector3.UP, Vector3(0.09, 0.16, 0.09))
			_trepa(n, e, 0.0, 0.5)
			_brota(n, _p(eje, "bola", s, TOXICO, Vector3(0, 0.175, 0), Vector3.UP, Vector3.ONE * 0.014), 0.45)
		6: # brote con dos cotiledones que se abren
			_p(eje, "cono", m, MUSGO, Vector3(0, -0.02, 0), Vector3.UP, Vector3(0.05, 0.08, 0.05))
			for side: float in [-1.0, 1.0]:
				_brota(n, _p(eje, "petalo", h, BROTE, Vector3(0, 0.055, 0), Vector3(side, 0.5, 0), Vector3.ONE * 0.07), 0.2, 0.4)
		7: # hojas de roble que se pegan en espiral
			for j in 9:
				var a := j * 2.2
				var hj := _p(eje, "hoja", h, MUSGO if j % 2 else HOJA, _dir(a) * 0.05 + Vector3(0, j * 0.018 - 0.07, 0), _dir(a + 1.6, 0.5), Vector3.ONE * 0.07)
				hj.set_instance_shader_parameter(&"lobulos", 0.35)
				_brota(n, hj, j * 0.06)
		8: # zarzas enroscadas al antebrazo
			for j in 3:
				_brota(n, _p(eje, "trenza", m, CORTEZA, Vector3(0, -0.04 - j * 0.07, 0), Vector3(0.2 * j - 0.2, 1, 0), Vector3.ONE * (0.055 + 0.008 * j)), j * 0.15)
		9: # astas que crecen de la punta del arma
			for side: float in [-1.0, 1.0]:
				_trepa(n, _p(eje, "asta", m, HUESO, Vector3(0, 0.06, 0), Vector3(side * 0.4, 1, 0), Vector3.ONE * 0.15, 0.0 if side > 0.0 else PI), 0.0, 0.55)
		10: # dos sámaras girando enfrentadas
			for side: float in [-1.0, 1.0]:
				_p(eje, "hoja", h, BROTE, Vector3(side * 0.07, 0, 0), Vector3(side, 0.2, 0.6), Vector3.ONE * 0.075)
				_p(eje, "bola", m, RAMA, Vector3(side * 0.07, 0, 0), Vector3.UP, Vector3.ONE * 0.016)
		11: # pétalos blancos que se juntan en la palma
			for j in 7:
				var p := _p(eje, "petalo", h, BLANCO, _dir(TAU * j / 7.0) * 0.14, _dir(TAU * j / 7.0, 0.2), Vector3.ONE * 0.055)
				_vuela(n, p, -p.position * 1.4, 0.0, 0.0, j * 0.02)
				_brota(n, p, 0.0, 0.3)
		12: # musgo que crece y suelta esporas
			for j in 8:
				_brota(n, _p(eje, "bola", m, MUSGO, VfxElements.aim(_dir(j * 2.4, j * 0.2 - 0.7)).y * 0.045, Vector3.UP, Vector3.ONE * 0.022), j * 0.07)
			VfxParticles.add(n, &"esporas", &"zarza", 0.5, 0.1, 0.4)
		13: # sol naciente: rayos ámbar en abanico
			_p(eje, "bola", s, AMBAR, Vector3(0, 0.06, 0), Vector3.UP, Vector3.ONE * 0.02)
			for j in 7:
				var a := PI * j / 6.0
				_brota(n, _p(eje, "brizna", s, AMBAR, Vector3(0, 0.06, 0), Vector3(cos(a), sin(a), 0), Vector3(0.2, 0.17, 0.17)), j * 0.05)
		14: # un collar de colmillos que se cierra
			for j in 8:
				var a := TAU * j / 8.0
				var c := _p(eje, "cono", m, HUESO, _dir(a) * 0.13, -_dir(a), Vector3(0.06, 0.05, 0.06))
				_vuela(n, c, -_dir(a) * 0.14, -0.2, 0.0, j * 0.03)
				_brota(n, c, 0.0, 0.25)
		15: # alas de avispa zumbando
			var alas: Array[MeshInstance3D] = []
			for side: float in [-1.0, 1.0]:
				alas.append(_p(eje, "petalo", s, HIELO, Vector3(0, 0.02, 0), Vector3(side, 0.6, 0.2), Vector3(0.05, 0.11, 0.05)))
			_p(eje, "cono", s, AMBAR, Vector3(0, -0.04, 0), Vector3.UP, Vector3(0.14, 0.13, 0.14))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 2:
					alas[k].visible = int(age * 40.0 + k) % 2 == 0)
		16: # flor de hielo que se abre en la mano
			for j in 6:
				var a := TAU * j / 6.0
				var p := _p(eje, "hoja", h, HIELO, Vector3(0, 0.03, 0), _dir(a, 0.7), Vector3(0.05, 0.11, 0.05))
				_brota(n, p, 0.1 + j * 0.05, 0.35)
			VfxParticles.add(n, &"glints", &"hielo", 0.4, 0.09, 0.4)
		17: # espinas que erizan el puño
			for j in 14:
				var d := _dir(j * 2.4, sin(j * 1.3)).normalized()
				_brota(n, _p(eje, "cono", m, CORTEZA, d * 0.04, d, Vector3(0.07, 0.07, 0.07)), j * 0.03, 0.15)
		18: # honguitos brotando del dorso
			for j in 5:
				var p := Vector3((j - 2) * 0.028, 0.02 + 0.012 * sin(j * 3.0), 0.01)
				_brota(n, _p(eje, "hongo", m, VIOLETA, p, Vector3((j - 2) * 0.25, 1, 0.2), Vector3.ONE * (0.045 + 0.012 * (j % 2))), j * 0.12, 0.3)
		19: # garras largas que salen de los nudillos
			for j in 4:
				_brota(n, _p(eje, "zarpa", m, HUESO, Vector3((j - 1.5) * 0.028, 0.02, -0.08), Vector3.UP, Vector3(0.09, 0.09, 0.17)), j * 0.05, 0.14)
		20: # penacho de cardo que se esponja
			_p(eje, "erizo", m, MUSGO, Vector3.ZERO, Vector3.UP, Vector3.ONE * 0.03)
			for j in 12:
				var d := _dir(j * 2.4, 0.5 + 0.5 * sin(j)).normalized()
				_brota(n, _p(eje, "brizna", h, VIOLETA, Vector3(0, 0.02, 0), d, Vector3(0.12, 0.09, 0.09)), j * 0.025)
		21: # hilos de raíz que envuelven un capullo
			_p(eje, "bola", s, AMBAR, Vector3(0, 0.02, 0), Vector3.UP, Vector3(0.03, 0.045, 0.03))
			for j in 4:
				_trepa(n, _p(eje, "arco", m, RAMA, Vector3(0, -0.045, 0), Vector3.UP, Vector3(0.1, 0.11, 0.1), j * PI / 4.0), j * 0.12, 0.3)
		22: # raíz gruesa que sube desde abajo hasta cada mano
			for j in 3:
				_trepa(n, _p(eje, "raiz", m, CORTEZA, _dir(j * 2.1) * 0.05 + Vector3(0, -0.34, 0), Vector3.UP, Vector3(0.22, 0.34, 0.22), j * 2.1), j * 0.08, 0.6)
		23: # manojo de pasto y florcitas
			for j in 11:
				_brota(n, _p(eje, "brizna", h, BROTE if j % 3 else BLANCO, Vector3((j - 5) * 0.012, -0.02, 0), Vector3((j - 5) * 0.13, 1, sin(j * 2.0) * 0.3), Vector3(0.15, 0.13, 0.13)), j * 0.03)
		24: # remolino de escarcha alrededor del arma
			for j in 6:
				_p(eje, "cono", s, HIELO, _dir(j * 1.9) * 0.06 + Vector3(0, j * 0.03 - 0.07, 0), _dir(j * 1.9 + 1.6, 0.3), Vector3(0.07, 0.06, 0.07))
			VfxParticles.add(n, &"glints", &"hielo", 0.5, 0.12, 0.5)
		25: # púas que se abren en abanico entre los dedos
			for j in 7:
				_brota(n, _p(eje, "cono", m, HUESO if j % 2 else RAMA, Vector3.ZERO, Vector3((j - 3) * 0.22, 1, -0.2), Vector3(0.035, 0.2, 0.035)), j * 0.06)
		26: # capullos en órbita que revientan en flor
			for j in 4:
				var c := _dir(TAU * j / 4.0) * 0.09
				for k in 4:
					_brota(n, _p(eje, "petalo", h, ROSA, c, _dir(TAU * k / 4.0, 0.6), Vector3.ONE * 0.032), 0.15 + j * 0.15)
				_p(eje, "bola", s, AMBAR, c, Vector3.UP, Vector3.ONE * 0.01)
		27: # la cara del guardián, astas y ojos
			_brota(n, _p(eje, "placa", m, CORTEZA, Vector3(0, 0.07, 0), Vector3.UP, Vector3(0.055, 0.09, 0.055)), 0.0)
			for side: float in [-1.0, 1.0]:
				_trepa(n, _p(eje, "asta", m, RAMA, Vector3(side * 0.025, 0.11, 0), Vector3(side * 0.5, 1, 0), Vector3.ONE * 0.11, 0.0 if side > 0.0 else PI), 0.2, 0.4)
				_brota(n, _p(eje, "bola", s, AMBAR, Vector3(side * 0.018, 0.085, 0.012), Vector3.UP, Vector3.ONE * 0.008), 0.4)
		28: # raíces que se cierran como un puño
			for j in 5:
				var d := _dir(TAU * j / 5.0)
				_trepa(n, _p(eje, "raiz", m, RAMA, d * 0.1 + Vector3(0, -0.06, 0), -d * 0.9 + Vector3.UP, Vector3.ONE * 0.16), j * 0.05, 0.45)
		29: # piedritas y tierra que se levantan temblando
			for j in 9:
				var p := _p(eje, "losa", m, PIEDRA, _dir(j * 2.4) * (0.06 + 0.012 * j) + Vector3(0, -0.14, 0), Vector3.UP, Vector3.ONE * (0.012 + 0.003 * (j % 3)))
				_vuela(n, p, Vector3(0, 0.22 + 0.02 * j, 0), 0.25, 2.0, j * 0.05)
	var vel: float = [5.0, 2.6, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 1.6, 0.0, 9.0, 0.0, 0.0, 0.4, -1.8, 0.0, -0.7, 1.2, 0.0, 0.0, 3.4, -2.6, 0.0, 0.0, -4.5, 0.0, 2.0, 0.0, -1.2, 0.0][i]
	var tiembla := 1.0 if i in [3, 4, 14, 19, 29] else 0.0
	n.tracks.append(func(age: float, delta: float) -> void:
		eje.rotate_y(vel * delta)
		eje.position.x = tiembla * sin(age * 47.0) * 0.004
		eje.scale = Vector3.ONE * (1.0 + 0.45 * Firma.carga_de(n)))
	n.glow(AMBAR if i in [1, 4, 13, 15, 21, 27] else (HIELO if i in [16, 24] else VERDE), 0.35, 1.2)
	return n

# ---------------- salida (todas las técnicas) ----------------

static func salida(i: int, spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	match i % 5:
		0:
			return _disparo(i, spec, desde, dir)
		1:
			return _cura(i, spec, Firma.piso(desde), false)
		2:
			var n := Firma.nuevo(spec, Firma.piso(desde), 0.6)
			var color: Color = [CORTEZA, HOJA, MUSGO, CORTEZA, CORTEZA, RAMA][i / 5]
			for j in 6: # el material sube del suelo hacia el escudo
				var d := _dir(TAU * j / 6.0)
				var mi := _p(n, ["placa", "hoja", "bola", "cono", "raiz", "asta"][i / 5], _hoj() if i == 7 else _mad(), color, d * 0.9, Vector3.UP, Vector3.ONE * (0.09 if i == 12 else 0.3))
				_vuela(n, mi, Vector3(0, 2.8, 0) - d * 0.3, 6.0, 4.0, j * 0.02)
			return n
		3:
			var n := Firma.nuevo(spec, desde + dir * 0.9, 0.5) # semilla de la arboleda que se tira
			var color: Color = [CORTEZA, MUSGO, AMBAR, VIOLETA, BLANCO, RAMA][i / 5]
			var mi := _p(n, ["raiz", "erizo", "bola", "hongo", "brizna", "trenza"][i / 5], _mad(), color, Vector3.ZERO, dir, Vector3.ONE * 0.09)
			_vuela(n, mi, dir * 9.0 + Vector3(0, 2.0, 0), 14.0, 11.0)
			return n
	return Firma.nada(spec, desde)

static func _disparo(i: int, spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	var n := Firma.nuevo(spec, desde + dir * 0.9, 0.35, 0.15)
	var k := i / 5
	var color: Color = [HOJA, TOXICO, BROTE, AMBAR, VIOLETA, HUESO][k]
	for j in 5:
		var a := TAU * j / 5.0
		var lado := (VfxElements.aim(dir) * _dir(a)).normalized()
		var mi := _p(n, ["hoja", "bola", "petalo", "brizna", "brizna", "cono"][k], _mad() if k in [1, 5] else _hoj(), color,
			lado * 0.04, lado, Vector3.ONE * (0.012 if k == 1 else 0.09))
		_vuela(n, mi, lado * 0.8 + dir * (1.0 + k * 0.5), 5.0 if k == 1 else 1.0, 8.0)
	return n

# ---------------- proyectiles ----------------

static func proyectil(i: int, spec: SpellSpec) -> VfxNode:
	if i % 5 != 0:
		return null
	var n := Firma.nodo(spec)
	var cuerpo := Node3D.new()
	n.add_child(cuerpo)
	var m := _mad()
	var h := _hoj()
	var s := _sav()
	var giro := Vector3.ZERO
	match i:
		0: # erizo que rueda dejando dos zarcillos
			_p(cuerpo, "erizo", m, RAMA, Vector3.ZERO, Vector3.UP, Vector3.ONE * 0.17)
			_p(cuerpo, "bola", s, VERDE, Vector3.ZERO, Vector3.UP, Vector3.ONE * 0.075)
			for side: float in [-1.0, 1.0]:
				_p(cuerpo, "raiz", s, VERDE, Vector3(side * 0.08, 0, 0.1), Vector3(side * 0.35, 0, 1), Vector3.ONE * 0.55)
			giro = Vector3(7, 0, 5)
		5: # espina larga y dentada que gotea
			_p(cuerpo, "espina", m, CORTEZA, Vector3.ZERO, Vector3.UP, Vector3.ONE * 0.6)
			_p(cuerpo, "bola", s, TOXICO, Vector3(0, 0, -0.34), Vector3.UP, Vector3(0.035, 0.035, 0.07))
			VfxParticles.add(n, &"gotas", &"veneno", 1.4, 0.04, 0.8, false, Vector3.ZERO, {"local": false})
		10: # dos sámaras que se persiguen
			for side: float in [-1.0, 1.0]:
				_p(cuerpo, "bola", m, RAMA, Vector3(side * 0.16, 0, 0), Vector3.UP, Vector3(0.05, 0.05, 0.08))
				_p(cuerpo, "hoja", h, BROTE, Vector3(side * 0.16, 0, 0), Vector3(side * 0.5, side * 0.3, 1), Vector3.ONE * 0.34)
			giro = Vector3(0, 0, 13)
		15: # aguijón fino con alas borrosas
			_p(cuerpo, "cono", s, AMBAR, Vector3(0, 0, 0.2), Vector3.FORWARD, Vector3(0.22, 0.6, 0.22))
			_p(cuerpo, "bola", m, CORTEZA, Vector3(0, 0, 0.23), Vector3.UP, Vector3(0.055, 0.055, 0.09))
			var alas: Array[MeshInstance3D] = []
			for side: float in [-1.0, 1.0]:
				alas.append(_p(cuerpo, "petalo", s, HIELO, Vector3(0, 0, 0.2), Vector3(side, 0.45, 0.35), Vector3(0.14, 0.25, 0.14)))
			n.tracks.append(func(age: float, _d: float) -> void:
				for k in 2:
					alas[k].rotation.z = sin(age * 70.0) * 0.6 * (1.0 if k else -1.0)
				cuerpo.position.y = sin(age * 55.0) * 0.012)
		20: # cabeza de cardo con penacho, rueda a los tumbos
			_p(cuerpo, "erizo", m, MUSGO, Vector3.ZERO, Vector3.UP, Vector3.ONE * 0.18)
			for j in 16:
				var d := _dir(j * 2.4, 0.9 + 0.3 * sin(j)).normalized()
				_p(cuerpo, "brizna", h, VIOLETA, d * 0.1, d, Vector3(0.5, 0.26, 0.26))
			giro = Vector3(9, 2, 0)
			n.tracks.append(func(age: float, _d: float) -> void:
				cuerpo.position.y = absf(sin(age * 11.0)) * 0.1)
		25: # manojo de púas que se va abriendo
			var puas: Array[MeshInstance3D] = []
			for j in 5:
				var off := Vector3.ZERO if j == 0 else Vector3(cos(j * PI / 2.0), sin(j * PI / 2.0), 0) * 0.1
				puas.append(_p(cuerpo, "cono", m, HUESO, off + Vector3(0, 0, 0.3), Vector3.FORWARD, Vector3(0.16, 0.65, 0.16)))
				_p(cuerpo, "hoja", h, MUSGO, off + Vector3(0, 0, 0.28), Vector3(off.x, off.y, 0.3), Vector3.ONE * 0.12)
			n.tracks.append(func(age: float, _d: float) -> void:
				var abre := 1.0 + minf(age * 2.5, 1.6)
				for j in range(1, 5):
					puas[j].position.x = cos(j * PI / 2.0) * 0.1 * abre
					puas[j].position.y = sin(j * PI / 2.0) * 0.1 * abre)
	if giro != Vector3.ZERO:
		n.tracks.append(func(_age: float, delta: float) -> void:
			cuerpo.rotate_object_local(giro.normalized(), giro.length() * delta))
	n.glow(AMBAR if i == 15 else VERDE, 0.9, 2.5)
	return n

# ---------------- impactos ----------------

static func impacto(i: int, spec: SpellSpec, pos: Vector3, normal: Vector3) -> VfxNode:
	if i % 5 == 1:
		return _cura(i, spec, Firma.piso(pos), true)
	var n := Firma.nuevo(spec, pos, 2.4, 0.6)
	var m := _mad()
	var h := _hoj()
	var s := _sav()
	var suelo := Firma.piso(pos, 3.0, 1.2) - pos
	var base := VfxElements.aim(normal)
	if i % 5 != 0: # golpe de otra técnica (ecos, legendarios): solo hojas
		VfxParticles.add(n, &"hojas", &"zarza", 0.8, 0.2, 0.6, true)
		return n
	match i:
		0: # la semilla prende: un brote espinoso donde pegó y otro en el piso
			for j in 5:
				var d := base * _dir(TAU * j / 5.0, 0.8).normalized()
				_trepa(n, _p(n, "raiz", m, RAMA, Vector3.ZERO, d, Vector3.ONE * 0.45, j * 1.3), 0.0, 0.3)
				_brota(n, _p(n, "hoja", h, BROTE, d * 0.3, d + Vector3.UP, Vector3.ONE * 0.16), 0.18)
			for j in 3:
				_trepa(n, _p(n, "raiz", m, CORTEZA, suelo, _dir(j * 2.1, 1.6), Vector3.ONE * 0.4, j), 0.2, 0.4)
		5: # la espina queda clavada y le salen ampollas
			_p(n, "espina", m, CORTEZA, normal * 0.16, Vector3.UP, Vector3.ONE * 0.55).basis = Basis.looking_at(-normal, Vector3.RIGHT if absf(normal.y) > 0.95 else Vector3.UP).scaled(Vector3.ONE * 0.55)
			for j in 6:
				var d := base * _dir(j * 2.4, 0.15).normalized()
				_brota(n, _p(n, "bola", s, TOXICO, d * (0.09 + 0.03 * j), Vector3.UP, Vector3.ONE * (0.035 + 0.008 * (j % 3))), 0.08 + j * 0.09, 0.5)
			for j in 5:
				_brota(n, _p(n, "bola", s, TOXICO, suelo + _dir(j * 2.4) * 0.12 * j + Vector3(0, 0.02, 0), Vector3.UP, Vector3(0.18, 0.012, 0.18)), 0.3 + j * 0.1, 0.6)
		10: # las dos sámaras bajan girando como hélices
			for side: float in [-1.0, 1.0]:
				var eje := Node3D.new()
				n.add_child(eje)
				_p(eje, "hoja", h, BROTE, Vector3.ZERO, Vector3(1, 0.25, 0), Vector3.ONE * 0.42)
				_p(eje, "bola", m, RAMA, Vector3.ZERO, Vector3.UP, Vector3.ONE * 0.055)
				n.tracks.append(func(age: float, delta: float) -> void:
					eje.rotate_y(side * 15.0 * delta)
					var t := minf(age * 0.8, 1.0)
					eje.position = Vector3(side * 0.55 * minf(age * 2.0, 1.0), lerpf(0.2, suelo.y + 0.05, t), 0))
			VfxParticles.add(n, &"hojas", &"zarza", 0.7, 0.1, 0.5, true)
		15: # astillas ámbar en estrella y un ala que cae
			for j in 11:
				var d := (base * _dir(j * 2.4, 0.3 + 0.5 * sin(j))).normalized()
				var a := _p(n, "cono", s, AMBAR, Vector3.ZERO, d, Vector3(0.09, 0.4, 0.09))
				_vuela(n, a, d * 1.6, 1.0, 0.0, 0.05)
				_brota(n, a, 0.0, 0.08)
			var ala := _p(n, "petalo", h, BLANCO, Vector3.ZERO, Vector3(1, 0.2, 0), Vector3.ONE * 0.2)
			_vuela(n, ala, Vector3(0.3, -0.5, 0.2), 0.3, 4.0)
		20: # el cardo se deshace en penachos que flotan y un aro de púas aturde
			for j in 14:
				var d := _dir(j * 2.4, sin(j * 1.7)).normalized()
				var pen := Node3D.new()
				n.add_child(pen)
				for k in 4:
					_p(pen, "brizna", h, BLANCO if j % 2 else VIOLETA, Vector3.ZERO, _dir(k * 1.6, 0.8), Vector3.ONE * 0.13)
				_vuela(n, pen, d * (1.0 - 0.02 * j) + Vector3(0, 0.3, 0), 0.6, 1.5)
			var aro := _p(n, "trenza", m, MUSGO, Vector3.ZERO, normal, Vector3.ONE * 0.1)
			n.tracks.append(func(age: float, _d: float) -> void:
				aro.scale = Vector3.ONE * (0.1 + 0.7 * minf(age * 6.0, 1.0))
				aro.rotate_object_local(Vector3.UP, 0.25))
		25: # lluvia: caen púas alrededor del golpe y quedan clavadas
			for j in 14:
				var p := suelo + _dir(j * 2.4) * (0.15 + 0.1 * j)
				var pua := _p(n, "cono", m, HUESO if j % 2 else RAMA, p + Vector3(0, 3.0, 0), Vector3(0.1 * sin(j), -1, 0.1 * cos(j)), Vector3(0.14, 0.6, 0.14))
				var espera := j * 0.045
				n.tracks.append(func(age: float, _d: float) -> void:
					pua.position = p + Vector3(0, lerpf(3.0, 0.5, clampf((age - espera) / 0.18, 0.0, 1.0)), 0)
					pua.visible = age >= espera)
	VfxParticles.add(n, &"debris", &"zarza", 0.4, 0.1, 0.35, true)
	n.glow(AMBAR if i == 15 else VERDE, 1.6, 3.0, Vector3.ZERO, 0.5)
	return n

# ---------------- curas (brotes) ----------------

## `aliado` = versión chica sobre el curado; si no, la grande a los pies del druida.
static func _cura(i: int, spec: SpellSpec, pos: Vector3, aliado: bool) -> VfxNode:
	var n := Firma.nuevo(spec, pos, 1.8, 0.5)
	var k := 0.6 if aliado else 1.0
	var m := _mad()
	var h := _hoj()
	var s := _sav()
	var color := VERDE
	match i:
		1: # dos hebras de savia que suben enroscadas
			var hebras := Node3D.new()
			n.add_child(hebras)
			for j in 2:
				for t in 14:
					var a := j * PI + t * 0.6
					var p := _dir(a) * 0.75 * k + Vector3(0, t * 0.14, 0)
					_brota(n, _p(hebras, "bola", s, AMBAR if j else VERDE, p, _dir(a + 1.6, 0.35), Vector3(0.035, 0.12, 0.035) * k), t * 0.045)
			n.tracks.append(func(_age: float, delta: float) -> void: hebras.rotate_y(3.5 * delta))
			color = AMBAR
		6: # tres brotes que empujan la tierra y abren sus hojas
			for j in 3:
				var d := _dir(TAU * j / 3.0 - PI / 2.0) * 1.05 * k
				_trepa(n, _p(n, "raiz", m, MUSGO, d, Vector3.UP, Vector3(0.5, 0.75, 0.5) * k, j), j * 0.1, 0.35)
				for side: float in [-1.0, 1.0]:
					_brota(n, _p(n, "petalo", h, BROTE, d + Vector3(0, 0.7 * k, 0), Vector3(d.z * side, 0.45, -d.x * side), Vector3.ONE * 0.45 * k), 0.35 + j * 0.1, 0.4)
				for t in 3:
					_brota(n, _p(n, "losa", m, PIEDRA, d + _dir(t * 2.1) * 0.18, Vector3.UP, Vector3.ONE * 0.07 * k), j * 0.1)
			color = BROTE
		11: # nenúfar blanco que se abre plano y sus pétalos se van volando
			for j in 10:
				var d := _dir(TAU * j / 10.0)
				var p := _p(n, "petalo", h, BLANCO, d * 0.35 * k + Vector3(0, 0.05, 0), d + Vector3(0, 0.08, 0), Vector3.ONE * 0.85 * k)
				_vuela(n, p, d * 0.35 + Vector3(0, 1.7, 0), -0.4, 2.2, 0.7 + j * 0.02)
				_brota(n, p, 0.0, 0.3)
			VfxParticles.add(n, &"esporas", &"flor", 1.0, 1.0 * k, 0.8, true, Vector3(0, 0.4, 0))
			color = BLANCO
		16: # flor de invierno: seis pétalos de hielo y agujas de escarcha
			var c := _dir(-PI / 2.0) * (0.0 if aliado else 1.4)
			for j in 6:
				var d := _dir(TAU * j / 6.0)
				_brota(n, _p(n, "hoja", h, HIELO, c + Vector3(0, 0.1, 0), d + Vector3(0, 0.55, 0), Vector3(0.7, 0.9, 0.7) * k), j * 0.05, 0.45)
				_brota(n, _p(n, "cono", s, HIELO, c + d * 0.55 * k, d * 0.3 + Vector3.UP, Vector3(0.45, 0.55, 0.45) * k), 0.3 + j * 0.04)
			_brota(n, _p(n, "bola", s, BLANCO, c + Vector3(0, 0.2, 0), Vector3.UP, Vector3.ONE * 0.13 * k), 0.25)
			VfxParticles.add(n, &"glints", &"hielo", 1.4, 1.2 * k, 1.0, true, Vector3(0, 1.4, 0))
			color = HIELO
		21: # capullo que se raja y despliega hojas como alas ámbar
			var c := _dir(-PI / 2.0) * (0.0 if aliado else 1.3)
			for j in 4:
				var d := _dir(TAU * j / 4.0 + 0.4)
				var cas := _p(n, "placa", m, CORTEZA, c + d * 0.22 * k + Vector3(0, 0.45 * k, 0), Vector3.UP, Vector3(0.3, 0.9, 0.3) * k)
				cas.basis = Basis.looking_at(-d) * Basis.from_scale(Vector3(0.3, 0.9, 0.3) * k)
				_vuela(n, cas, d * 2.0 + Vector3(0, 1.0, 0), 7.0, 5.0, 0.55)
				_brota(n, cas, 0.0, 0.15)
			for side: float in [-1.0, 1.0]:
				for j in 6:
					_brota(n, _p(n, "hoja", s, AMBAR, c + Vector3(side * 0.1, 0.5 * k, 0), Vector3(side * (0.3 + j * 0.22), 1.0 - j * 0.14, 0.1), Vector3.ONE * (1.25 - j * 0.11) * k), 0.55 + j * 0.035, 0.3)
			color = AMBAR
		26: # alfombra de flores que revientan en espiral
			for j in (6 if aliado else 16):
				var p := _dir(j * 2.4) * (0.4 + 0.17 * j) * k
				var tono: Color = [ROSA, BLANCO, AMBAR, VIOLETA][j % 4]
				for t in 5:
					_brota(n, _p(n, "petalo", h, tono, p + Vector3(0, 0.12, 0), _dir(TAU * t / 5.0, 0.45), Vector3.ONE * 0.19 * k), j * 0.035, 0.25)
				_brota(n, _p(n, "bola", s, AMBAR, p + Vector3(0, 0.15, 0), Vector3.UP, Vector3.ONE * 0.04 * k), j * 0.035)
			VfxParticles.add(n, &"flores", &"flor", 1.0, 1.8 * k, 1.2, true, Vector3(0, 1.2, 0))
			color = ROSA
		_:
			VfxParticles.add(n, &"hojas", &"zarza", 0.8, 0.3, 0.6, true, Vector3(0, 1.0, 0))
	n.glow(color, 1.8, 4.0, Vector3(0, 0.8, 0), 1.5)
	return n

# ---------------- cortezas (escudos) ----------------

## El nodo cuelga del pecho (piso en y = -1). Nada tapa el centro de la vista.
static func escudo(i: int, spec: SpellSpec) -> VfxNode:
	if i % 5 != 2:
		return null
	var n := Firma.nodo(spec, 0.4)
	var R := maxf(spec.radius, 1.0)
	var m := _mad()
	var h := _hoj()
	var s := _sav()
	var piezas: Array[Node3D] = []
	match i:
		2: # cinco placas que trepan y quedan respirando
			for j in 5:
				var d := _dir(TAU * j / 5.0 + PI / 2.0 + 0.63)
				var p := _p(n, "placa", m, CORTEZA, d * R, Vector3.UP, Vector3(0.55, 1.3, 0.55))
				p.basis = Basis.looking_at(-d) * Basis.from_scale(Vector3(0.55, 1.3, 0.55))
				_brota(n, p, j * 0.07, 0.4)
				var alto := -0.35
				n.tracks.append(func(age: float, _d: float) -> void:
					p.position.y = lerpf(-1.5, alto, clampf(age * 2.2 - j * 0.15, 0.0, 1.0)) + 0.03 * sin(age * 1.8 + j))
				piezas.append(p)
		7: # dos aros de hojas de roble que giran al revés
			for piso_ in 2:
				var aro := Node3D.new()
				n.add_child(aro)
				for j in 11:
					var d := _dir(TAU * j / 11.0)
					var p := _p(aro, "hoja", h, HOJA if j % 3 else AMBAR, d * R + Vector3(0, -0.85 + piso_ * 0.75, 0), Vector3(-d.z, 0.55, d.x), Vector3.ONE * 0.45)
					p.set_instance_shader_parameter(&"lobulos", 0.35)
					piezas.append(p)
				var v := 0.9 if piso_ else -0.6
				n.tracks.append(func(_age: float, delta: float) -> void: aro.rotate_y(v * delta))
		12: # manto: matas de musgo y barbas que cuelgan a los costados y atrás
			for j in 13:
				var a := PI * 0.02 + PI * 0.96 * j / 12.0 # z positivo = detrás
				var d := _dir(a)
				var p := Node3D.new()
				n.add_child(p)
				p.position = d * R + Vector3(0, -0.05 + 0.18 * sin(j * 2.1), 0)
				_p(p, "bola", m, MUSGO, Vector3.ZERO, Vector3.UP, Vector3(0.2, 0.13, 0.2))
				for t in 3:
					_p(p, "brizna", h, BROTE, Vector3((t - 1) * 0.09, 0, 0), Vector3(0.05 * (t - 1), -1, 0), Vector3(0.45, 0.45 + 0.14 * t, 0.45))
				_brota(n, p, j * 0.04)
				piezas.append(p)
			n.tracks.append(func(age: float, _d: float) -> void:
				for j in piezas.size():
					piezas[j].rotation.x = 0.12 * sin(age * 1.4 + j))
			VfxParticles.add(n, &"esporas", &"zarza", 1.2, R, 0.7, false, Vector3(0, -0.3, 0))
		17: # dos coronas de zarza trenzada, cintura y rodillas
			for j in 2:
				var aro := _p(n, "trenza", m, RAMA if j else CORTEZA, Vector3(0, -0.75 + j * 0.45, 0), Vector3(0.12 - 0.24 * j, 1, 0.05), Vector3.ONE * R)
				_brota(n, aro, j * 0.15, 0.35)
				var v := 1.6 if j else -1.1
				n.tracks.append(func(_age: float, delta: float) -> void: aro.rotate_y(v * delta))
				piezas.append(aro)
			for j in 6:
				var d := _dir(TAU * j / 6.0)
				piezas.append(_p(n, "cono", m, HUESO, d * R + Vector3(0, -0.55, 0), d, Vector3(0.35, 0.3, 0.35)))
		22: # cuatro contrafuertes de raíz que se anclan y arquean
			for j in 4:
				var d := _dir(TAU * j / 4.0 + PI / 4.0)
				var p := _p(n, "raiz", m, CORTEZA, d * R * 1.35 + Vector3(0, -1.0, 0), -d * 0.45 + Vector3.UP, Vector3(2.3, 1.5, 2.3), j * 1.6)
				_trepa(n, p, j * 0.08, 0.6)
				piezas.append(p)
				for t in 2:
					piezas.append(_p(n, "raiz", m, RAMA, d * R * 1.35 + Vector3(0, -0.98, 0), d.rotated(Vector3.UP, t * 1.4 - 0.7) + Vector3(0, 0.08, 0), Vector3.ONE * 0.6, t))
		27: # el guardián del bosque parado a tu espalda
			var g := Node3D.new()
			n.add_child(g)
			var cuerpo := Node3D.new()
			cuerpo.position = Vector3(0, -1.0, R * 0.9)
			g.add_child(cuerpo)
			_p(cuerpo, "raiz", m, CORTEZA, Vector3.ZERO, Vector3.UP, Vector3(3.4, 2.1, 3.4))
			_p(cuerpo, "placa", m, RAMA, Vector3(0, 2.25, -0.05), Vector3.UP, Vector3(0.3, 0.5, 0.3))
			var brazos: Array[MeshInstance3D] = []
			for side: float in [-1.0, 1.0]:
				_p(cuerpo, "asta", m, HUESO, Vector3(side * 0.15, 2.4, 0), Vector3(side * 0.6, 1, 0), Vector3.ONE * 0.95, 0.0 if side > 0.0 else PI)
				_p(cuerpo, "bola", s, AMBAR, Vector3(side * 0.09, 2.3, -0.14), Vector3.UP, Vector3.ONE * 0.04)
				brazos.append(_p(cuerpo, "raiz", m, CORTEZA, Vector3(side * 0.22, 1.6, 0), Vector3(side * 1.0, 0.1, -0.75), Vector3(1.6, 1.25, 1.6)))
			_brota(n, cuerpo, 0.0, 0.5)
			piezas.assign(cuerpo.get_children())
			var listo := [false]
			n.tracks.append(func(age: float, _d: float) -> void:
				var cam := g.get_viewport().get_camera_3d() if g.is_inside_tree() else null
				if cam:
					var f := -cam.global_basis.z
					var yaw := atan2(-f.x, -f.z)
					g.global_rotation.y = yaw if not listo[0] else lerp_angle(g.global_rotation.y, yaw, 0.08)
					listo[0] = true
				for k in 2:
					brazos[k].position.y = 1.6 + 0.08 * sin(age * 1.6 + k * PI))
	n.set_meta(&"fuerza", func(ratio: float) -> void:
		# Se le van cayendo pedazos a medida que se gasta.
		var quedan := ceili(piezas.size() * clampf(ratio, 0.0, 1.0))
		for j in piezas.size():
			if i != 27:
				piezas[j].visible = j < quedan
			else:
				(piezas[j] as MeshInstance3D).set_instance_shader_parameter(&"brillo", 0.2 + ratio))
	n.glow(AMBAR if i in [22, 27] else VERDE, 0.8, 3.0, Vector3(0, -0.4, 0.4))
	return n

static func golpe_escudo(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	var n := Firma.nuevo(spec, pos, 0.7, 0.3)
	var k := i / 5
	var color: Color = [CORTEZA, HOJA, MUSGO, HUESO, CORTEZA, AMBAR][k]
	for j in 7:
		var d := _dir(j * 2.4, 0.3 + sin(j)).normalized()
		var mi := _p(n, ["placa", "hoja", "bola", "cono", "raiz", "zarpa"][k], _sav() if k == 5 else (_hoj() if k == 1 else _mad()), color,
			d * 0.05, d, Vector3.ONE * [0.09, 0.2, 0.05, 0.25, 0.25, 0.5][k])
		_vuela(n, mi, d * (4.5 if k == 3 else 2.0), 0.0 if k == 3 else 7.0, 9.0)
	return n

static func rotura(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	var n := Firma.nuevo(spec, pos, 1.6, 0.5)
	var k := i / 5
	var R := maxf(spec.radius, 1.0)
	var color: Color = [CORTEZA, HOJA, MUSGO, RAMA, CORTEZA, CORTEZA][k]
	for j in 18:
		var d := _dir(TAU * j / 18.0, 0.0)
		var mi := _p(n, ["placa", "hoja", "brizna", "cono", "raiz", "losa"][k], _hoj() if k in [1, 2] else _mad(), color,
			d * R * 0.85 + Vector3(0, sin(j * 2.3) * 0.5 - 0.2, 0), _dir(j, 0.6), Vector3.ONE * [0.25, 0.3, 0.45, 0.4, 0.55, 0.14][k])
		_vuela(n, mi, d * (1.0 + 0.5 * sin(j)) + Vector3(0, 2.0, 0), 9.0, 7.0)
	if k == 5: # el guardián se deshace en astas y luz
		for side: float in [-1.0, 1.0]:
			_vuela(n, _p(n, "asta", _mad(), HUESO, Vector3(side * 0.3, 0.8, 0), Vector3(side, 1, 0), Vector3.ONE * 0.9), Vector3(side * 1.5, 1.0, 0), 8.0, 4.0)
		VfxParticles.add(n, &"motes", &"flor", 1.4, R, 1.5, true)
	VfxParticles.add(n, &"hojas", &"zarza", 1.0, R * 0.6, 0.8, true)
	return n

# ---------------- arboledas (zonas) ----------------

static func zona(i: int, spec: SpellSpec) -> VfxNode:
	var n := Firma.nodo(spec, 0.6)
	var R := maxf(spec.radius, 0.5)
	var m := _mad()
	var h := _hoj()
	var s := _sav()
	var color := VERDE
	VfxElements.seed_rng(311 + i)
	match i:
		3: # raíces bajas y lentas que reptan desde el centro
			for j in 11:
				var a := TAU * j / 11.0
				var largo := R * VfxElements.rf(0.8, 1.0)
				var p := _p(n, "raiz", m, CORTEZA if j % 2 else RAMA, _dir(a) * R * 0.04 + Vector3(0, 0.08, 0), _dir(a, 0.03), Vector3(1.6, largo, 1.6), VfxElements.rf(0, TAU))
				_trepa(n, p, j * 0.03, 0.9)
				var b := p.basis
				n.tracks.append(func(age: float, _d: float) -> void:
					p.basis = Basis(Vector3.UP, sin(age * 1.1 + j) * 0.1) * b)
				_trepa(n, _p(n, "raiz", m, RAMA, _dir(a + 0.2) * R * 0.55, _dir(a + 1.2, 0.35), Vector3.ONE * R * 0.3), 0.5 + j * 0.03, 0.5)
			color = RAMA
		8: # zarzal: cañas espinosas en arco que tiemblan
			for j in 16:
				var p := _dir(j * 2.4) * R * sqrt((j + 0.5) / 16.0) * 0.85
				var c := _p(n, "arco", m, CORTEZA if j % 3 else MUSGO, p, Vector3.UP, Vector3(1, VfxElements.rf(0.6, 1.1), 1) * minf(R * 0.45, 1.6), VfxElements.rf(0, PI))
				_trepa(n, c, j * 0.02, 0.35)
				var x := c.position.x
				n.tracks.append(func(age: float, _d: float) -> void:
					c.position.x = x + sin(age * 17.0 + j * 2.0) * 0.012)
		13: # claro del alba: abedules finos en el borde y rayos ámbar inclinados
			for j in 9:
				var p := _dir(TAU * j / 9.0) * R * 0.95
				var t := _p(n, "raiz", m, BLANCO, p, Vector3.UP, Vector3(0.9, VfxElements.rf(2.4, 3.2), 0.9), j)
				_trepa(n, t, j * 0.05, 0.7)
				for k in 3:
					_brota(n, _p(n, "hoja", h, AMBAR if k else BROTE, p + Vector3(0, t.scale.y * 0.92, 0), _dir(k * 2.1 + j, 0.3), Vector3.ONE * 0.45), 0.6 + j * 0.05)
			var rayos := Node3D.new()
			n.add_child(rayos)
			for j in 6:
				var p := _dir(j * 2.4) * R * 0.55
				_brota(n, _p(rayos, "brizna", s, AMBAR, p, Vector3(0.35, 1, 0.1), Vector3(3.0, 4.2, 3.0)), 0.3 + j * 0.08, 0.8)
			for c in rayos.get_children():
				(c as MeshInstance3D).set_instance_shader_parameter(&"brillo", 0.45)
			VfxParticles.add(n, &"flores", &"flor", 0.9, R * 0.8, 0.8, false, Vector3(0, 1.8, 0), {"vel": Vector2(0.1, 0.4), "life": 2.4})
			color = AMBAR
		18: # bosque venenoso: hongos que brotan y laten soltando esporas
			for j in 14:
				var p := _dir(j * 2.4) * R * sqrt((j + 0.5) / 14.0) * 0.92
				var alto := VfxElements.rf(0.35, 1.0) * minf(1.0 + R * 0.08, 1.5)
				var f := _p(n, "hongo", m, VIOLETA if j % 3 else TOXICO, p, Vector3(VfxElements.rf(-0.2, 0.2), 1, VfxElements.rf(-0.2, 0.2)), Vector3.ONE * alto)
				f.set_instance_shader_parameter(&"savia", TOXICO)
				var b := f.basis
				var espera := j * 0.05
				n.tracks.append(func(age: float, _d: float) -> void:
					var k := clampf((age - espera) * 4.0, 0.001, 1.0)
					var late := 1.0 + 0.12 * sin(age * 3.0 + j)
					f.basis = b * Basis.from_scale(Vector3(k * late, k * (2.0 - late), k * late)))
			VfxParticles.add(n, &"esporas", &"veneno", 1.6, R * 0.8, 1.4, false, Vector3(0, 0.8, 0))
			VfxParticles.add(n, &"mist", &"veneno", 0.9, R * 0.7, 0.5, false, Vector3(0, 0.25, 0))
			color = VIOLETA
		23: # prado sagrado: pasto y flores blancas que ondean, con luciérnagas
			var matas: Array[Node3D] = []
			var cant := clampi(int(R * R * 1.6), 14, 46)
			for j in cant:
				var mata := Node3D.new()
				n.add_child(mata)
				mata.position = _dir(j * 2.4) * R * sqrt((j + 0.5) / float(cant))
				for k in 3:
					_p(mata, "brizna", h, BROTE if k else HOJA, Vector3.ZERO, Vector3((k - 1) * 0.35, 1, 0.1), Vector3(0.9, VfxElements.rf(0.35, 0.65), 0.6))
				if j % 3 == 0:
					for k in 4:
						_p(mata, "petalo", h, BLANCO, Vector3(0, 0.55, 0), _dir(k * PI / 2.0, 0.35), Vector3.ONE * 0.13)
					_p(mata, "bola", s, AMBAR, Vector3(0, 0.57, 0), Vector3.UP, Vector3.ONE * 0.035)
				_brota(n, mata, j * 0.012)
				matas.append(mata)
			n.tracks.append(func(age: float, _d: float) -> void:
				for mata in matas:
					mata.rotation.z = 0.22 * sin(age * 2.2 + mata.position.x * 0.9 + mata.position.z * 0.5))
			VfxParticles.add(n, &"motes", &"flor", 0.7, R * 0.8, 0.7, false, Vector3(0, 0.9, 0))
			color = BLANCO
		28: # prisión: raíces del perímetro que se cierran en cúpula y aprietan
			var alto := minf(R, 3.4)
			var jaula := Node3D.new()
			n.add_child(jaula)
			for j in 12:
				var a := TAU * j / 12.0
				var c := _p(jaula, "arco", m, CORTEZA if j % 2 else RAMA, Vector3.ZERO, Vector3.UP, Vector3(R * 2.0, alto, 2.6), -a)
				_trepa(n, c, j * 0.03, 0.45)
			for j in 3:
				_brota(n, _p(jaula, "trenza", m, MUSGO, Vector3(0, alto * (0.25 + 0.3 * j), 0), Vector3.UP, Vector3.ONE * R * [0.95, 0.8, 0.5][j]), 0.4 + j * 0.1)
			n.tracks.append(func(age: float, _d: float) -> void:
				var aprieta := 1.0 - 0.06 * pow(maxf(0.0, sin(age * TAU)), 8.0)
				jaula.scale = Vector3(aprieta, 2.0 - aprieta, aprieta))
		_:
			pass
	# Borde del radio real: siempre a la vista.
	var cuantas := clampi(int(R * 5.0), 14, 34)
	var tono: Color = [RAMA, MUSGO, AMBAR, VIOLETA, BLANCO, CORTEZA][i / 5]
	for j in cuantas:
		var a := TAU * j / cuantas
		var borde := _p(n, ["cono", "cono", "petalo", "bola", "petalo", "raiz"][i / 5], h if i in [13, 23] else m, tono,
			_dir(a) * R + Vector3(0, 0.02, 0), _dir(a, 0.25 if i in [3, 8, 28] else 1.2), Vector3.ONE * (0.09 if i == 18 else 0.3))
		_brota(n, borde, 0.02 * j)
	n.glow(color, 1.1, R * 1.6 + 1.0, Vector3(0, 1.0, 0))
	return n

## Latido (solo si un legendario hace pulsar la arboleda o en el rugido, donde el cuerpo va en estallido).
static func pulso(i: int, spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	if i % 5 == 4:
		return Firma.nada(spec, pos)
	var n := Firma.nuevo(spec, Firma.piso(pos, 3.0, 0.1), 0.6, 0.3)
	for j in 12:
		var d := _dir(TAU * j / 12.0)
		var mi := _p(n, "hoja", _hoj(), HOJA, d * radio * 0.2, d + Vector3(0, 0.3, 0), Vector3.ONE * 0.3)
		_vuela(n, mi, d * radio * 1.6, 0.0, 6.0)
	return n

# ---------------- rugidos (nova) ----------------

static func estallido(i: int, spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	var suelo := Firma.piso(pos, 3.0, 0.1) + Vector3(0, 0.04, 0)
	var n := Firma.nuevo(spec, suelo, 1.9, 0.6)
	var m := _mad()
	var h := _hoj()
	var s := _sav()
	var R := maxf(radio, 0.5)
	var color := AMBAR
	if i % 5 != 4:
		VfxParticles.add(n, &"hojas", &"zarza", 1.2, R * 0.5, 1.0, true)
		return n
	match i:
		4: # rugido del oso: huellas que pisan hacia afuera y tres arcos de zarpa
			for dir_ in 4:
				var a := TAU * dir_ / 4.0 + 0.4
				for paso in 3:
					var p := _dir(a) * R * (0.25 + 0.3 * paso) + _dir(a + PI / 2.0) * (0.25 if paso % 2 else -0.25)
					var pata := _p(n, "pata", s, AMBAR, p, Vector3.UP, Vector3.ONE * minf(0.7, R * 0.13))
					pata.basis = Basis(Vector3.UP, -a - PI / 2.0).scaled(Vector3.ONE * minf(0.7, R * 0.13))
					_brota(n, pata, paso * 0.07, 0.1)
			for j in 9:
				var a := TAU * j / 9.0
				var z := _p(n, "zarpa", s, HUESO, Vector3(0, 0.9, 0), Vector3.UP, Vector3.ONE)
				var b := Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 0.5)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := minf(age * 4.0, 1.0)
					z.transform = Transform3D(b.scaled(Vector3.ONE * (0.4 + R * 0.45 * t)), _dir(a) * R * 0.85 * t + Vector3(0, 0.9, 0))
					z.set_instance_shader_parameter(&"fade", clampf(1.6 - age * 2.5, 0.0, 1.0)))
		9: # bramido: astas que barren hacia afuera y empujan hojas, dejando surcos
			for j in 9:
				var a := TAU * j / 9.0
				var asta := _p(n, "asta", m, HUESO, Vector3.ZERO, _dir(a, 0.75), Vector3.ONE * minf(R * 0.22, 1.3), j)
				var surco := _p(n, "brizna", m, CORTEZA, _dir(a) * R * 0.15 + Vector3(0, 0.01, 0), _dir(a), Vector3(2.2, 0.001, 0.05))
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := 1.0 - pow(1.0 - clampf(age / 0.35, 0.0, 1.0), 3.0)
					asta.position = _dir(a) * R * (0.15 + 0.85 * t)
					surco.basis = VfxElements.aim(_dir(a)) * Basis.from_scale(Vector3(2.2, maxf(0.001, R * 0.85 * t), 0.05)))
			for j in 20:
				var d := _dir(j * 2.4)
				_vuela(n, _p(n, "hoja", h, HOJA, d * 0.6 + Vector3(0, 0.3 + 0.05 * j, 0), d, Vector3.ONE * 0.22), d * R * 1.4, 2.0, 9.0)
			color = VERDE
		14: # llamada de la manada: lobos de hojas que saltan en todas direcciones
			for j in 7:
				var a := TAU * j / 7.0
				var lobo := _p(n, "lobo", s, VERDE, Vector3.ZERO, Vector3.UP, Vector3.ONE * 0.8)
				lobo.set_instance_shader_parameter(&"brillo", 1.1)
				var b := Basis.looking_at(_dir(a))
				var espera := 0.035 * j
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf((age - espera) / 0.55, 0.0, 1.0)
					lobo.position = _dir(a) * R * t + Vector3(0, sin(t * PI * 2.0) * sin(t * PI * 2.0) * 0.7, 0)
					lobo.basis = b * Basis(Vector3.RIGHT, cos(t * PI * 2.0) * 0.3)
					lobo.set_instance_shader_parameter(&"fade", 1.0 - smoothstep(0.75, 1.0, t)))
				for paso in 4:
					_brota(n, _p(n, "pata", s, BROTE, _dir(a) * R * (0.2 + 0.2 * paso), Vector3.UP, Vector3.ONE * 0.22), 0.1 * paso)
			VfxParticles.add(n, &"hojas", &"zarza", 1.2, R * 0.4, 1.2, true, Vector3(0, 0.8, 0))
			color = VERDE
		19: # garra sísmica: tres surcos en abanico por delante y garras que salen en fila, y atrás igual
			for lado in 2:
				for j in 3:
					var a := -PI / 2.0 + (j - 1) * 0.55 + lado * PI
					var cam := n.get_viewport().get_camera_3d()
					if cam:
						var f := -cam.global_basis.z
						a += atan2(f.z, f.x) + PI / 2.0
					var tajo := _p(n, "zarpa", s, AMBAR, _dir(a) * R * 0.5 + Vector3(0, 0.02, 0), Vector3.UP, Vector3.ONE)
					tajo.basis = Basis(Vector3.UP, -a - PI / 2.0) * Basis.from_scale(Vector3(R * 0.35, 1, R))
					_trepa(n, tajo, 0.0, 0.2)
					for k in 4:
						var p := _dir(a) * R * (0.22 + 0.24 * k)
						_brota(n, _p(n, "zarpa", m, HUESO, p + Vector3(0, 0.35, 0), _dir(a + PI / 2.0), Vector3(0.9 + 0.25 * k, 1.0, 1.0 + 0.3 * k)), k * 0.06, 0.12)
						_vuela(n, _p(n, "losa", m, PIEDRA, p, Vector3.UP, Vector3.ONE * 0.14), _dir(a + 1.5 * (k % 2 * 2 - 1)) * 1.6 + Vector3(0, 3.0, 0), 9.0, 8.0, k * 0.06)
			VfxParticles.add(n, &"debris", &"zarza", 1.2, R * 0.5, 1.0, true)
		24: # aullido del invierno: espiral de ventisca y corona de carámbanos
			var torbellino := Node3D.new()
			n.add_child(torbellino)
			for j in 30:
				var t := j / 30.0
				var p := _dir(j * 0.85) * (0.5 + R * 0.75 * t) + Vector3(0, 0.2 + t * 2.4, 0)
				_brota(n, _p(torbellino, "brizna", s, HIELO, p, _dir(j * 0.85 + PI / 2.0, 0.2), Vector3(2.0, 0.9, 1.0)), t * 0.3)
			n.tracks.append(func(_age: float, delta: float) -> void: torbellino.rotate_y(7.0 * delta))
			for j in 16:
				var a := TAU * j / 16.0
				_brota(n, _p(n, "cono", s, HIELO, _dir(a) * R * 0.92, _dir(a, 1.4), Vector3(1.2, 0.8 + 0.35 * (j % 3), 1.2)), 0.12 + 0.01 * j, 0.14)
			VfxParticles.add(n, &"glints", &"hielo", 2.0, R * 0.8, 2.0, true, Vector3(0, 1.0, 0))
			color = HIELO
		29: # furia de la tierra: tres olas de losas y raíces que se levantan
			for ola in 3:
				var cant := 7 + ola * 4
				for j in cant:
					var a := TAU * j / cant + ola * 0.3
					var d := _dir(a)
					var p := d * R * (0.3 + 0.32 * ola)
					var losa := _p(n, "losa", m, PIEDRA, p, Vector3.UP + d * 0.7, Vector3.ONE * (0.32 + 0.1 * ola), j)
					var full := losa.transform
					var espera := ola * 0.09
					n.tracks.append(func(age: float, _d: float) -> void:
						var t := clampf((age - espera) / 0.16, 0.001, 1.0)
						losa.transform = full.scaled_local(Vector3(1, t * (1.0 + 1.4 * maxf(0.0, 1.0 - (age - espera) * 1.6)), 1)))
					if j % 3 == 0:
						_trepa(n, _p(n, "raiz", m, CORTEZA, p, d * 0.6 + Vector3.UP, Vector3.ONE * (1.2 + 0.4 * ola)), espera, 0.25)
			VfxParticles.add(n, &"debris", &"fisico", 1.6, R * 0.6, 1.6, true)
			VfxParticles.add(n, &"puff", &"zarza", 1.4, R * 0.7, 0.8, true)
	n.glow(color, 2.6, R * 1.4 + 2.0, Vector3(0, 1.2, 0), 1.2)
	VfxLib.shake(0.25 if i != 29 else 0.55, 0.3)
	return n

static func rayo(_i: int, _spec: SpellSpec, _desde: Vector3, _hasta: Vector3) -> VfxNode:
	return null

static func haz(_i: int, _spec: SpellSpec) -> VfxNode:
	return null

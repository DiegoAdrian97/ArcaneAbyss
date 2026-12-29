extends RefCounted
## Firmas del Ninja: humo, tinta, papel, shuriken, siluetas a medio borrar, hojas y pinceladas negras de borde claro.

const TINTA := [Color(0.015, 0.015, 0.025), Color(0.92, 0.89, 0.8)]
const ROJO := [Color(0.62, 0.04, 0.02), Color(0.95, 0.75, 0.55)]
const PAPEL := [Color(0.88, 0.83, 0.68), Color(0.35, 0.29, 0.2)]
const LACRE := [Color(0.7, 0.07, 0.04), Color(0.22, 0.01, 0.0)]
const METAL := [Color(0.1, 0.11, 0.14), Color(0.8, 0.84, 0.9)]
const HOJA := [Color(0.24, 0.38, 0.1), Color(0.55, 0.5, 0.14)]
const BRASA := [Color(2.2, 1.1, 0.25), Color(1.2, 0.25, 0.02)]
const HUMO := [Color(0.13, 0.13, 0.15), Color(0.55, 0.55, 0.58)]
const NIEBLA := [Color(0.42, 0.44, 0.46), Color(0.75, 0.77, 0.79)]
const NEGRO := [Color(0.015, 0.012, 0.02), Color(0.1, 0.08, 0.13)]

## Malla | movimiento | material, una por técnica.
const HUELLAS := [
	"estrella_de_cuatro|gira_plana|acero_mate", "cortina_de_bocanadas|se_levanta|humo", "atado_de_clavos|tumba_y_ametralla|clavos",
	"pincel_recto|puntazo_bajo|tinta", "abrojos|saltan|hierro", "estrellas_de_tres|abren_en_abanico|tinta", "silueta_en_fila|se_borra|tinta",
	"cohete_rojo|chispea_y_revienta|confeti", "faja_de_seda|ondula|seda", "cuerdas_tensas|latiguean|alambre_con_etiquetas",
	"kunai_con_sello|recto_y_cuelga|acero_y_papel", "lunas_de_tinta|orbitan_al_frente|luna", "caja_laqueada|enso_que_se_abre|laca",
	"figura_fantasma|cruza_y_corta|aguada", "red_trenzada|se_cierra_hacia_arriba|cuerda", "aguja_con_rizo|remolino|viento",
	"bancos_bajos|se_arrastran|niebla", "campana|arcos_en_ondas|bronce", "galon_de_pincel|golpe_seco|tinta_gruesa",
	"sables_de_tinta|brotan_en_ronda|sombra_negra", "disco_dentado|sierra_vertical|acero_dentado", "copos_quemados|caen|ceniza",
	"mina_chata|surtidor|esquirlas", "tres_lunas_y_hojas|danzan_en_ronda|hojarasca", "resorte_de_alambre|salta_en_helice|alambre",
	"kunais_en_hilera|caen_de_arriba|goterones", "plumas_negras|se_cierran_arriba|plumas", "abanico_solar|amanece|papel_rojo",
	"trazo_caligrafico|desciende_y_sella|lacre", "eslabones|disparan_en_arco|cadena"]

const GESTOS := [
	["r", [-0.12, -0.08, -0.4], [-10, 60, 80], [0.3, -0.08, -0.66], [-80, -30, -30], [0.42, -0.1, -0.52], [-70, -55, -50], [0, -0.3, 0], "canto"],
	["ambas", [0.06, -0.12, -0.42], [70, 30, 20], [0.14, -0.34, -0.5], [-40, 10, 0], [0.2, -0.38, -0.46], [-60, 0, 0], [-0.3, 0, 0], "punio"],
	["r", [0.34, 0.14, -0.34], [70, -10, 0], [0.1, -0.1, -0.68], [-80, 0, 0], [0.08, -0.22, -0.6], [-100, 0, 0], [0.12, -0.24, 0], "abierta"],
	["l", [0.24, -0.34, -0.34], [-120, 0, 0], [0.12, -0.14, -0.72], [-95, 0, 0], [0.14, -0.14, -0.62], [-90, 0, 0], [-0.12, 0.14, 0], "punio"],
	["r", [0.14, -0.22, -0.4], [20, 40, 60], [0.36, -0.3, -0.56], [-50, -40, -60], [0.44, -0.34, -0.45], [-60, -60, -80], [-0.2, -0.2, 0], "abierta"],
	["r", [0.0, -0.18, -0.36], [20, 70, 100], [0.26, -0.02, -0.68], [-60, -20, 0], [0.32, 0.02, -0.56], [-40, -40, -20], [0.08, -0.34, 0], "apunta"],
	["ambas", [0.04, -0.06, -0.46], [10, 20, -20], [0.3, -0.24, -0.4], [-30, -30, 40], [0.34, -0.3, -0.34], [-40, -40, 60], [0.22, 0, 0], "sello"],
	["r", [0.16, -0.26, -0.34], [-60, 0, 30], [0.14, 0.04, -0.6], [-20, 0, 0], [0.16, 0.06, -0.52], [0, 10, -10], [0.16, 0.1, 0], "punio"],
	["r", [0.36, -0.02, -0.4], [0, -50, -70], [0.02, -0.14, -0.66], [-90, 10, 80], [-0.18, -0.12, -0.54], [-90, 40, 100], [0, 0.4, 0.05], "agarre"],
	["ambas", [0.02, -0.14, -0.5], [-10, 0, 90], [0.36, -0.16, -0.5], [-10, 0, 90], [0.38, -0.18, -0.48], [-10, 10, 90], [-0.06, 0, 0], "punio"],
	["r", [0.3, 0.06, -0.3], [40, -10, -10], [0.12, -0.06, -0.72], [-90, 0, 10], [0.12, -0.14, -0.62], [-105, 0, 10], [-0.08, -0.14, 0], "agarre"],
	["ambas", [0.08, 0.04, -0.46], [60, 30, 30], [0.22, 0.02, -0.56], [20, -10, -20], [0.24, 0.0, -0.54], [20, -15, -30], [0.04, 0, 0], "sello"],
	["r", [0.3, -0.3, -0.34], [-40, -20, -20], [0.1, -0.02, -0.66], [-30, 0, 20], [0.06, 0.06, -0.58], [10, 0, 30], [0.2, 0.18, 0], "abierta"],
	["r", [0.34, -0.14, -0.3], [-80, -40, -40], [0.04, -0.12, -0.76], [-90, 20, 0], [-0.1, -0.16, -0.6], [-90, 45, 20], [-0.16, 0.28, -0.08], "agarre"],
	["ambas", [0.1, -0.3, -0.42], [-60, 0, 60], [0.3, 0.1, -0.54], [30, -20, -20], [0.34, 0.14, -0.5], [40, -30, -30], [0.24, 0, 0], "garra"],
	["r", [0.14, 0.0, -0.3], [-90, 30, 0], [0.12, -0.04, -0.78], [-90, -20, 0], [0.14, -0.06, -0.7], [-90, -30, 0], [-0.1, 0.04, 0], "apunta"],
	["l", [0.1, -0.06, -0.42], [80, 20, 0], [0.34, -0.18, -0.5], [-10, -50, -40], [0.42, -0.2, -0.44], [-20, -70, -50], [0, -0.22, 0], "abierta"],
	["r", [0.22, -0.1, -0.32], [10, 40, 60], [0.14, -0.08, -0.7], [-40, 0, 90], [0.14, -0.08, -0.66], [-40, 0, 90], [-0.04, 0.12, 0], "abierta"],
	["r", [0.3, -0.18, -0.32], [-20, -20, -80], [0.08, -0.02, -0.74], [-60, 20, -90], [0.12, -0.08, -0.6], [-50, 10, -80], [-0.14, 0.2, 0], "canto"],
	["ambas", [0.12, 0.16, -0.44], [20, 0, 40], [0.34, -0.3, -0.46], [-90, -30, -20], [0.38, -0.34, -0.42], [-110, -35, -20], [-0.26, 0, 0], "conjuro"],
	["r", [0.34, -0.28, -0.36], [-90, -30, -50], [0.14, 0.02, -0.68], [-20, 10, 0], [0.06, 0.08, -0.56], [20, 20, 20], [0.14, -0.2, 0], "apunta"],
	["l", [0.14, 0.12, -0.38], [110, 0, 0], [0.24, -0.26, -0.52], [-30, -20, -30], [0.28, -0.32, -0.48], [-50, -25, -40], [-0.2, -0.1, 0], "relajada"],
	["r", [0.2, -0.04, -0.36], [30, 20, 40], [0.12, -0.38, -0.58], [-100, 0, 10], [0.12, -0.4, -0.56], [-105, 0, 10], [-0.4, 0.06, 0], "garra"],
	["ambas", [0.3, 0.02, -0.4], [-30, -40, -60], [-0.02, -0.06, -0.62], [-70, 40, 40], [0.34, -0.22, -0.46], [-100, -40, -40], [0, 0.45, 0], "agarre"],
	["r", [0.0, -0.36, -0.46], [-90, 0, 90], [0.32, -0.06, -0.52], [-40, -30, 0], [0.4, 0.0, -0.46], [-20, -45, -20], [0.1, -0.16, 0], "punio"],
	["r", [0.24, 0.16, -0.3], [90, 0, -20], [0.2, -0.2, -0.7], [-100, 0, 0], [0.2, -0.26, -0.62], [-115, 0, 0], [-0.3, -0.12, 0], "abierta"],
	["ambas", [0.02, -0.1, -0.44], [-20, 0, -40], [0.32, 0.12, -0.44], [60, -20, -40], [0.36, 0.16, -0.4], [70, -30, -50], [0.3, 0, 0], "abierta"],
	["r", [0.14, -0.34, -0.44], [-70, 40, 60], [0.14, 0.1, -0.56], [40, -10, -20], [0.14, 0.14, -0.52], [55, -15, -25], [0.28, 0.08, 0], "abierta"],
	["r", [0.1, 0.16, -0.42], [20, 0, 0], [0.1, -0.24, -0.62], [-120, 0, 0], [0.1, -0.24, -0.62], [-120, 0, 0], [-0.3, 0, 0], "sello"],
	["ambas", [0.34, -0.06, -0.42], [-40, -60, -90], [0.02, -0.2, -0.58], [-80, 40, 60], [-0.02, -0.24, -0.52], [-90, 50, 70], [-0.12, 0.12, 0], "punio"]]

static func huella(i: int) -> String:
	return HUELLAS[i] if i >= 0 and i < HUELLAS.size() else ""

static func materiales() -> Array[Material]:
	return [_tinta(), _papel(), _humo_mat()]

static func gesto(i: int, _spec: SpellSpec) -> Dictionary:
	var g: Array = GESTOS[i]
	return Firma.armar_gesto(g[0], [_v(g[1]), _v(g[2])], [_v(g[3]), _v(g[4])], [_v(g[5]), _v(g[6])], _v(g[7]), StringName(g[8]))

static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])

# ---------------- piezas ----------------

static func _tinta() -> ShaderMaterial:
	return VfxLib.mat("firma_ninja_tinta")

static func _papel() -> ShaderMaterial:
	return VfxLib.mat("firma_ninja_papel")

static func _humo_mat() -> ShaderMaterial:
	return VfxLib.mat("firma_ninja_humo")

## Forma plana en XY, abanico desde el centro (vale para siluetas estrelladas). UV.y 1 = borde.
static func _poli(clave: String, pts: Array) -> Mesh:
	return Firma.malla("ni_" + clave, func() -> Mesh:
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

## Pincelada en XY que sigue punto(t): gorda al apoyar, fina al levantar. UV.x = avance del trazo.
static func _cinta(clave: String, punto: Callable, ancho: float, tramos := 24) -> Mesh:
	return Firma.malla("ni_" + clave, func() -> Mesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for k in tramos + 1:
			var t := float(k) / tramos
			var p: Vector2 = punto.call(t)
			var d: Vector2 = (punto.call(minf(t + 0.01, 1.0)) - punto.call(maxf(t - 0.01, 0.0))).normalized()
			var lado := d.orthogonal() * ancho * 0.5 * clampf(t * 7.0, 0.25, 1.0) * (1.0 - 0.7 * t * t)
			for s: float in [-1.0, 1.0]:
				st.set_uv(Vector2(t, s))
				st.add_vertex(Vector3(p.x + lado.x * s, p.y + lado.y * s, 0.0))
		return st.commit())

static func _recta() -> Mesh:
	return _cinta("recta", func(t: float) -> Vector2: return Vector2(t - 0.5, 0.0), 1.0, 10)

static func _arco(clave: String, de: float, a: float, radio: float, ancho: float) -> Mesh:
	return _cinta(clave, func(t: float) -> Vector2: return Vector2.from_angle(lerpf(de, a, t)) * radio, ancho, 36)

static func _estrella(puntas: int, hondo: float) -> Mesh:
	var pts := []
	for k in puntas * 2:
		pts.append(Vector2.from_angle(TAU * k / (puntas * 2.0)) * (0.5 if k % 2 == 0 else 0.5 * hondo))
	return _poli("estrella%d_%d" % [puntas, int(hondo * 100)], pts)

static func _sierra() -> Mesh:
	var pts := []
	for k in 16:
		pts.append(Vector2.from_angle(TAU * k / 16.0) * 0.5)
		pts.append(Vector2.from_angle(TAU * (k + 0.15) / 16.0) * 0.37)
	return _poli("sierra", pts)

static func _kunai() -> Mesh:
	return _poli("kunai", [Vector2(0.5, 0), Vector2(0.14, 0.14), Vector2(0.0, 0.03), Vector2(-0.3, 0.03), Vector2(-0.36, 0.09),
		Vector2(-0.5, 0), Vector2(-0.36, -0.09), Vector2(-0.3, -0.03), Vector2(0.0, -0.03), Vector2(0.14, -0.14)])

static func _aguja() -> Mesh:
	return _poli("aguja", [Vector2(0.5, 0), Vector2(0.2, 0.03), Vector2(-0.5, 0.012), Vector2(-0.5, -0.012), Vector2(0.2, -0.03)])

static func _hoja() -> Mesh:
	return _poli("hoja", [Vector2(0.5, 0), Vector2(0.18, 0.2), Vector2(-0.2, 0.22), Vector2(-0.5, 0), Vector2(-0.2, -0.22), Vector2(0.18, -0.2)])

static func _pluma() -> Mesh:
	return _poli("pluma", [Vector2(0.5, 0), Vector2(0.2, 0.11), Vector2(-0.06, 0.08), Vector2(-0.12, 0.15), Vector2(-0.3, 0.07),
		Vector2(-0.5, 0.01), Vector2(-0.3, -0.04), Vector2(0.1, -0.09)])

static func _tarjeta() -> Mesh:
	return _poli("tarjeta", [Vector2(-0.5, 0.2), Vector2(0.5, 0.2), Vector2(0.5, -0.2), Vector2(-0.5, -0.2)])

static func _cuadro() -> Mesh:
	return _poli("cuadro", [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)])

static func _esquirla() -> Mesh:
	return _poli("esquirla", [Vector2(0.5, 0), Vector2(-0.5, 0.18), Vector2(-0.34, -0.16)])

static func _eslabon() -> Mesh:
	return _cinta("eslabon", func(t: float) -> Vector2: return Vector2(cos(t * TAU) * 0.5, sin(t * TAU) * 0.3), 0.22, 16)

## Figura encapuchada de frente (maciza, sin borde): la silueta del Ninja.
static func _silueta() -> Mesh:
	return Firma.malla("ni_silueta", func() -> Mesh:
		var pts := PackedVector2Array([Vector2(-0.3, 0), Vector2(-0.14, 0), Vector2(0.0, 0.55), Vector2(0.14, 0), Vector2(0.3, 0),
			Vector2(0.2, 0.8), Vector2(0.24, 0.98), Vector2(0.42, 0.76), Vector2(0.52, 0.82), Vector2(0.28, 1.34), Vector2(0.11, 1.4),
			Vector2(0.17, 1.56), Vector2(0.08, 1.76), Vector2(-0.08, 1.76), Vector2(-0.17, 1.56), Vector2(-0.11, 1.4), Vector2(-0.28, 1.34),
			Vector2(-0.52, 0.82), Vector2(-0.42, 0.76), Vector2(-0.24, 0.98), Vector2(-0.2, 0.8)])
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in Geometry2D.triangulate_polygon(pts):
			st.set_uv(Vector2(pts[k].y / 1.76, 0.0))
			st.add_vertex(Vector3(pts[k].x, pts[k].y, 0.0))
		return st.commit())

static func _p(n: Node3D, m: Mesh, mat_: Material, col: Array, pos := Vector3.ZERO, rot := Vector3.ZERO, esc := Vector3.ONE) -> MeshInstance3D:
	var mi := Firma.pieza(n, m, mat_, Transform3D.IDENTITY, {&"col_a": col[0], &"col_b": col[1]})
	mi.position = pos
	mi.rotation_degrees = rot
	mi.scale = esc
	return mi

static func _ink(n: Node3D, m: Mesh, pos := Vector3.ZERO, rot := Vector3.ZERO, esc := Vector3.ONE, col: Array = TINTA) -> MeshInstance3D:
	return _p(n, m, _tinta(), col, pos, rot, esc)

static func _pl(n: Node3D, m: Mesh, col: Array, pos := Vector3.ZERO, rot := Vector3.ZERO, esc := Vector3.ONE) -> MeshInstance3D:
	return _p(n, m, _papel(), col, pos, rot, esc)

static func _bocanada(n: Node3D, pos: Vector3, tam: Vector2, col: Array = HUMO) -> MeshInstance3D:
	var mi := _p(n, VfxLib.mesh(&"quad"), _humo_mat(), col, pos, Vector3.ZERO, Vector3(tam.x, tam.y, 1.0))
	mi.set_instance_shader_parameter(&"semilla", fposmod(pos.x * 5.7 + pos.y * 2.3 + pos.z * 9.1, 1.0))
	return mi

## La bocanada crece, deriva y se deshace.
static func _soplar(n: VfxNode, mi: MeshInstance3D, hasta: Vector3, crece: float, dur: float, t0 := 0.0) -> void:
	var a := mi.position
	var s := mi.scale
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf((age - t0) / dur, 0.0, 1.0)
		mi.visible = age >= t0
		mi.position = a.lerp(hasta, 1.0 - (1.0 - t) * (1.0 - t))
		mi.scale = Vector3(s.x * (1.0 + (crece - 1.0) * t), s.y * (1.0 + (crece - 1.0) * t), 1.0)
		mi.set_instance_shader_parameter(&"disolver", maxf(0.0, t - 0.45) * 1.7))

static func _grupo(n: Node3D, pos := Vector3.ZERO) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	n.add_child(g)
	return g

static func _trazo(n: VfxNode, mi: MeshInstance3D, t0: float, dur: float, cola := 2.0) -> void:
	mi.set_instance_shader_parameter(&"avance", 0.0)
	mi.set_instance_shader_parameter(&"cola", cola)
	n.tracks.append(func(age: float, _d: float) -> void:
		var x := clampf((age - t0) / dur, 0.0, 2.0)
		mi.set_instance_shader_parameter(&"avance", x if cola > 1.0 else x * (1.0 + cola)))

static func _ir(n: VfxNode, x: Node3D, a: Vector3, b: Vector3, t0: float, dur: float) -> void:
	x.position = a
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf((age - t0) / dur, 0.0, 1.0)
		x.position = a.lerp(b, 1.0 - (1.0 - t) * (1.0 - t)))

## Pieza lanzada con gravedad que se clava donde toca `suelo`.
static func _volar(n: VfxNode, x: Node3D, v: Vector3, giro: float, suelo := 0.02) -> void:
	var a := x.position
	n.tracks.append(func(age: float, _d: float) -> void:
		var p := a + v * age + Vector3(0, -6.0, 0) * age * age
		x.visible = true
		if p.y > suelo:
			x.position = p
			x.rotation.z = age * giro)

static func _en(spec: SpellSpec, pos: Vector3, dir: Vector3, vida: float) -> VfxNode:
	var n := Firma.nuevo(spec, pos, vida, vida * 0.4)
	n.global_basis = Firma.rumbo(dir)
	return n

## Maestría y especialización: recortes de papel que se sueltan.
static func _extra(n: VfxNode, spec: SpellSpec, pos: Vector3) -> void:
	if spec == null:
		return
	for k in spec.mastery + (1 if spec.path != "" else 0):
		var p := _pl(n, _tarjeta(), PAPEL if k < spec.mastery else LACRE, pos, Vector3(0, 0, k * 67), Vector3.ONE * 0.11)
		_ir(n, p, pos, pos + Vector3((k - 1.5) * 0.28, -0.35 - 0.07 * k, 0.05), 0.05 * k, 0.7)

# ---------------- carga ----------------

static func carga(i: int, spec: SpellSpec, _ancla: Node3D) -> VfxNode:
	var n := Firma.nodo(spec, 0.12)
	var g := _grupo(n)
	var y := Vector3.UP
	var mover := func(_a: float, _q: float) -> void: pass
	match i:
		0: # el shuriken gira entre los dedos
			var p := _pl(g, _estrella(4, 0.34), METAL, y * 0.09, Vector3.ZERO, Vector3.ONE * 0.13)
			mover = func(a: float, q: float) -> void: p.rotation.z = a * (5.0 + 20.0 * q)
		1: # humo que se escapa del puño
			var bs: Array[MeshInstance3D] = []
			for k in 3:
				bs.append(_bocanada(g, Vector3((k - 1) * 0.04, 0, 0), Vector2.ONE * 0.05))
			mover = func(a: float, q: float) -> void:
				for k in 3:
					var s := fposmod(a * 0.8 + k * 0.33, 1.0)
					bs[k].position = Vector3((k - 1) * (0.03 + 0.08 * s), -0.02 - 0.12 * s, 0)
					bs[k].scale = Vector3.ONE * (0.02 + (0.05 + 0.04 * q) * s)
		2: # atado de clavos con la mecha encendida
			_pl(g, _tarjeta(), PAPEL, y * 0.08, Vector3(0, 0, 90), Vector3(0.14, 0.2, 1))
			for k in 5:
				_pl(g, _aguja(), METAL, Vector3((k - 2) * 0.014, 0.1, 0), Vector3(0, 0, 90 + (k - 2) * 22), Vector3(0.2, 0.6, 1))
			var f := _pl(g, _estrella(5, 0.3), BRASA, y * 0.2, Vector3.ZERO, Vector3.ONE * 0.04)
			mover = func(a: float, q: float) -> void:
				f.rotation.z = a * 31.0
				f.scale = Vector3.ONE * (0.03 + 0.04 * q) * (1.0 + 0.3 * sin(a * 43.0))
		3: # la hoja asoma de la manga
			var p := _pl(g, _kunai(), METAL, Vector3.ZERO, Vector3(0, 0, 90), Vector3(0.26, 0.14, 1))
			mover = func(_a: float, q: float) -> void: p.position.y = -0.14 + 0.24 * q
		4: # abrojos que se barajan en la palma
			var ps: Array[MeshInstance3D] = []
			for k in 4:
				ps.append(_pl(g, _estrella(4, 0.14), METAL, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.06))
			mover = func(a: float, q: float) -> void:
				for k in 4:
					ps[k].position = Vector3(cos(k * 1.57 + a * 2.0) * 0.05, 0.04 + 0.04 * q * absf(sin(a * 6.0 + k)), sin(k * 1.57 + a * 2.0) * 0.04)
					ps[k].rotation.z = a * 4.0 + k
		5: # tres estrellas que se despliegan como naipes
			var ps: Array[MeshInstance3D] = []
			for k in 3:
				ps.append(_ink(g, _estrella(3, 0.3), Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.11))
			mover = func(_a: float, q: float) -> void:
				for k in 3:
					ps[k].position = Vector3((k - 1) * 0.085 * q, 0.1 - absf(k - 1) * 0.025 * q, k * 0.004)
					ps[k].rotation.z = -(k - 1) * q
		6: # sello de manos: trazos que suben por los dedos
			var ps: Array[MeshInstance3D] = []
			for k in 3:
				var p := _ink(g, _recta(), Vector3((k - 1) * 0.04, 0.09, 0), Vector3(0, 0, 90), Vector3(0.16, 0.022, 1))
				_trazo(n, p, k * 0.2, 0.3)
				ps.append(p)
			mover = func(a: float, _q: float) -> void:
				for k in 3:
					ps[k].position.y = 0.09 + 0.012 * sin(a * 10.0 + k * 2.0)
		7: # la mecha del petardo se acorta
			_pl(g, _tarjeta(), LACRE, y * 0.07, Vector3(0, 0, 90), Vector3(0.14, 0.14, 1))
			var m := _pl(g, _recta(), PAPEL, Vector3.ZERO, Vector3(0, 0, 90), Vector3(0.1, 0.006, 1))
			var f := _pl(g, _estrella(6, 0.25), BRASA, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.05)
			mover = func(a: float, q: float) -> void:
				var largo := 0.1 * (1.0 - 0.8 * q) + 0.01
				m.scale.x = largo
				m.position.y = 0.14 + largo * 0.5
				f.position = Vector3(sin(a * 37.0) * 0.006, 0.14 + largo, 0)
				f.rotation.z = a * 25.0
		8: # la seda se enrosca en el antebrazo
			var p := _pl(g, _cinta("seda_mano", func(t: float) -> Vector2: return Vector2(sin(t * 10.0) * 0.06, t * 0.3 - 0.18), 0.03, 40), ROJO)
			mover = func(a: float, q: float) -> void:
				p.rotation.y = a * (3.0 + 5.0 * q)
				p.scale.x = 1.0 - 0.4 * q
		9: # el hilo se tensa entre las manos
			var p := _pl(g, _recta(), PAPEL, y * 0.05, Vector3.ZERO, Vector3(0.1, 0.004, 1))
			var t := _pl(g, _tarjeta(), LACRE, Vector3.ZERO, Vector3(0, 0, 90), Vector3.ONE * 0.05)
			mover = func(a: float, q: float) -> void:
				p.scale.x = 0.08 + 0.32 * q
				p.position.y = 0.05 + 0.004 * sin(a * 40.0) * q
				t.position = Vector3(0, 0.02, 0)
				t.rotation.z = PI / 2 + sin(a * 5.0) * 0.4
		10: # kunai al revés con el sello colgando
			_pl(g, _kunai(), METAL, y * 0.06, Vector3(0, 0, -90), Vector3.ONE * 0.22)
			var t := _pl(g, _tarjeta(), PAPEL, Vector3.ZERO, Vector3(0, 0, 90), Vector3.ONE * 0.11)
			mover = func(a: float, q: float) -> void:
				t.position = Vector3(sin(a * 6.0) * 0.025, 0.2, 0)
				t.rotation.z = PI / 2 + sin(a * 6.0) * (0.3 + 0.5 * q)
		11: # una luna menguante se completa
			var p := _ink(g, _arco("luna_mano", 1.2, 5.1, 0.09, 0.035), y * 0.12)
			_trazo(n, p, 0.0, 0.9)
			mover = func(a: float, _q: float) -> void: p.rotation.z = a * 0.8
		12: # la caja vibra cada vez más
			var p := _pl(g, _estrella(3, 1.0), LACRE, y * 0.1, Vector3.ZERO, Vector3.ONE * 0.13)
			var c := _ink(g, _arco("aro_caja", 0.0, TAU, 0.09, 0.016), y * 0.1)
			mover = func(a: float, q: float) -> void:
				p.position = Vector3(sin(a * 50.0), cos(a * 61.0), 0) * 0.008 * q + y * 0.1
				c.rotation.z = -a * 3.0
				c.scale = Vector3.ONE * (1.4 - 0.5 * q)
		13: # tu doble en miniatura se desprende de la mano
			var p := _ink(g, _silueta(), Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.11, HUMO)
			mover = func(a: float, q: float) -> void:
				p.position = Vector3(0.09 * q, 0.02, -0.03 * q)
				p.visible = q > 0.9 or int(a * 18.0) % 3 != 0
		14: # ovillo de red que se abre
			var ps: Array[MeshInstance3D] = []
			for k in 6:
				ps.append(_pl(g, _recta(), PAPEL, y * 0.09, Vector3(0, 0, k * 30), Vector3(0.04, 0.006, 1)))
			var aro := _pl(g, _arco("aro_red", 0.0, TAU, 0.5, 0.05), PAPEL, y * 0.09, Vector3.ZERO, Vector3.ONE * 0.04)
			mover = func(a: float, q: float) -> void:
				for k in 6:
					ps[k].scale.x = 0.05 + 0.17 * q
					ps[k].rotation.z = k * PI / 6 + a
				aro.scale = Vector3.ONE * (0.04 + 0.12 * q)
		15: # un rizo de viento envuelve la aguja
			_pl(g, _aguja(), METAL, y * 0.13, Vector3(0, 0, 90), Vector3(0.26, 0.5, 1))
			var p := _ink(g, _cinta("rizo_mano", func(t: float) -> Vector2: return Vector2(sin(t * 15.0) * 0.045 * (0.4 + t), t * 0.3 - 0.03), 0.012, 48), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, [NIEBLA[0], NIEBLA[1]])
			mover = func(a: float, q: float) -> void: p.rotation.y = a * (8.0 + 16.0 * q)
		16: # niebla que gotea de la mano izquierda
			var p := _bocanada(g, Vector3.ZERO, Vector2(0.14, 0.06), NIEBLA)
			var p2 := _bocanada(g, y * -0.05, Vector2(0.1, 0.04), NIEBLA)
			mover = func(a: float, q: float) -> void:
				p.scale = Vector3(0.1 + 0.14 * q, 0.05 + 0.02 * sin(a * 3.0), 1)
				p2.position.x = sin(a * 2.0) * 0.05
		17: # la campana se hamaca
			var piv := _grupo(g, y * 0.18)
			_pl(piv, _campana(), [Color(0.55, 0.4, 0.1), Color(0.95, 0.8, 0.35)], y * -0.08, Vector3.ZERO, Vector3.ONE * 0.11)
			mover = func(a: float, q: float) -> void: piv.rotation.z = sin(a * 9.0) * (0.2 + 0.7 * q)
		18: # el filo de la mano se carga de tinta
			var p := _ink(g, _recta(), y * 0.08, Vector3(0, 0, 90), Vector3(0.2, 0.06, 1))
			_trazo(n, p, 0.0, 0.5)
			var go := _ink(g, _hoja(), Vector3.ZERO, Vector3(0, 0, -90), Vector3.ONE * 0.04)
			mover = func(a: float, _q: float) -> void:
				var s := fposmod(a * 1.2, 1.0)
				go.position.y = -0.03 - 0.14 * s * s
		19: # ronda de sables de tinta sobre las manos
			var piv := _grupo(g, y * 0.08)
			var ps: Array[MeshInstance3D] = []
			for k in 5:
				ps.append(_ink(piv, _kunai(), Vector3(cos(k * 1.256) * 0.1, 0, sin(k * 1.256) * 0.1), Vector3(0, 0, 90), Vector3(0.09, 0.09, 1), NEGRO))
			mover = func(a: float, q: float) -> void:
				piv.rotation.y = a * 2.5
				for k in 5:
					ps[k].scale = Vector3(0.05 + 0.1 * q, 0.09, 1)
		20: # el disco dentado gira de canto
			var p := _pl(g, _sierra(), METAL, y * 0.11, Vector3.ZERO, Vector3.ONE * 0.16)
			mover = func(a: float, q: float) -> void:
				p.rotation = Vector3(0, 1.1, -a * (8.0 + 26.0 * q))
		21: # copos que se desprenden de la manga quemada
			var ps: Array[MeshInstance3D] = []
			for k in 6:
				ps.append(_pl(g, _esquirla(), HUMO, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.03))
			mover = func(a: float, q: float) -> void:
				for k in 6:
					var s := fposmod(a * 0.55 + k * 0.17, 1.0)
					ps[k].position = Vector3(sin(k * 2.4 + a) * 0.07, 0.2 - 0.3 * s, cos(k * 2.4) * 0.05)
					ps[k].rotation = Vector3(a * 3.0 + k, a * 2.0, 0)
					ps[k].scale = Vector3.ONE * (0.025 + 0.02 * q)
		22: # la mina se arma: brotan las púas
			var p := _pl(g, _estrella(8, 0.92), METAL, y * 0.09, Vector3.ZERO, Vector3.ONE * 0.13)
			var ojo := _pl(g, _estrella(4, 1.0), BRASA, Vector3(0, 0.09, 0.005), Vector3.ZERO, Vector3.ONE * 0.03)
			var pu := _pl(g, _estrella(8, 0.2), METAL, Vector3(0, 0.09, -0.003), Vector3.ZERO, Vector3.ONE * 0.001)
			mover = func(a: float, q: float) -> void:
				pu.scale = Vector3.ONE * (0.1 + 0.14 * q)
				ojo.visible = int(a * (3.0 + 12.0 * q)) % 2 == 0
				p.rotation.z = q * 0.8
		23: # hojas que bailan en ocho alrededor de las hojas de acero
			var ps: Array[MeshInstance3D] = []
			for k in 5:
				ps.append(_pl(g, _hoja(), HOJA, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.06))
			mover = func(a: float, q: float) -> void:
				for k in 5:
					var t := a * (2.0 + 3.0 * q) + k * 1.256
					ps[k].position = Vector3(sin(t) * 0.12, 0.08 + sin(t * 2.0) * 0.06, cos(t) * 0.05)
					ps[k].rotation.z = t * 2.0
		24: # se enrolla el alambre en el puño
			var p := _pl(g, _cinta("rollo_mano", func(t: float) -> Vector2: return Vector2.from_angle(t * 22.0) * (0.03 + 0.06 * t), 0.007, 96), METAL, y * 0.05)
			_trazo(n, p, 0.0, 0.8)
			mover = func(a: float, q: float) -> void: p.rotation = Vector3(1.2, 0, a * (3.0 + 6.0 * q))
		25: # kunais que se acomodan en hilera sobre la mano
			var ps: Array[MeshInstance3D] = []
			for k in 5:
				ps.append(_pl(g, _kunai(), METAL, Vector3.ZERO, Vector3(0, 0, -90), Vector3.ONE * 0.11))
			mover = func(_a: float, q: float) -> void:
				for k in 5:
					var t := clampf(q * 5.0 - k, 0.0, 1.0)
					ps[k].position = Vector3((k - 2) * 0.05, 0.26 - 0.08 * t, 0)
					ps[k].visible = k == 0 or t > 0.0
		26: # plumas negras que se juntan entre las manos
			var ps: Array[MeshInstance3D] = []
			for k in 6:
				ps.append(_ink(g, _pluma(), Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.09, NEGRO))
			mover = func(a: float, q: float) -> void:
				for k in 6:
					var ang := k * 1.047 - a * 2.0
					ps[k].position = Vector3(cos(ang), sin(ang), 0) * (0.18 - 0.12 * q) + y * 0.08
					ps[k].rotation.z = ang + 2.2
		27: # el abanico de papel se despliega
			var ps: Array[MeshInstance3D] = []
			for k in 7:
				var piv := _grupo(g, y * 0.02)
				ps.append(_pl(piv, _esquirla(), LACRE if k % 2 else ROJO, y * 0.08, Vector3(0, 0, -90), Vector3(0.16, 0.12, 1)))
			mover = func(_a: float, q: float) -> void:
				for k in 7:
					(ps[k].get_parent() as Node3D).rotation.z = (k - 3) * (0.05 + 0.3 * q)
		28: # sello de papel entre dos dedos; la tinta lo cruza
			_pl(g, _tarjeta(), PAPEL, y * 0.14, Vector3(0, 0, 90), Vector3(0.2, 0.2, 1))
			var p := _ink(g, _recta(), Vector3(0, 0.14, 0.006), Vector3(0, 0, -90), Vector3(0.17, 0.035, 1), [TINTA[0], LACRE[0]])
			_trazo(n, p, 0.1, 0.8)
			mover = func(a: float, q: float) -> void: p.position.x = 0.004 * sin(a * 33.0) * q
		29: # eslabones que se desenrollan de las muñecas
			var ps: Array[MeshInstance3D] = []
			for k in 7:
				ps.append(_pl(g, _eslabon(), METAL, Vector3.ZERO, Vector3(0, (k % 2) * 65, 90), Vector3.ONE * 0.055))
			mover = func(a: float, q: float) -> void:
				for k in 7:
					ps[k].position = Vector3(sin(a * 4.0 + k * 0.7) * 0.05 * q, 0.2 - k * 0.04, cos(a * 4.0 + k * 0.7) * 0.03)
	n.tracks.append(func(a: float, _d: float) -> void: mover.call(a, Firma.carga_de(n)))
	return n

static func _campana() -> Mesh:
	return _poli("campana", [Vector2(-0.1, 0.5), Vector2(0.1, 0.5), Vector2(0.3, 0.2), Vector2(0.34, -0.25), Vector2(0.5, -0.45),
		Vector2(-0.5, -0.45), Vector2(-0.34, -0.25), Vector2(-0.3, 0.2)])

# ---------------- salida ----------------

static func salida(i: int, spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	if i in [1, 4, 6, 9, 11, 14, 16, 19, 21, 24, 26, 29]:
		return Firma.nada(spec, desde) # velos y trampas: se ven donde aparecen
	var n := _en(spec, desde, dir, 0.55 if i in [13, 23] else 0.34)
	var r := spec.range if i in [3, 8, 13, 18, 23, 28] and spec.range > 0.0 else 3.5
	var z := -minf(r * 0.5, 1.8)
	var c := Vector3(0, -0.2, z)
	var mano := Vector3(0.2, -0.26, -0.85)
	match i:
		0: # un latigazo corto de pincel
			var p := _ink(n, _arco("s0", 2.7, 1.1, 0.5, 0.05), Vector3(0.25, -0.7, -1.2))
			_trazo(n, p, 0.0, 0.09, 0.6)
		2:
			for k in 5:
				var p := _pl(n, _aguja(), METAL, mano, Vector3(0, 90 + (k - 2) * 16, 0), Vector3(0.3, 0.6, 1))
				_ir(n, p, mano, mano + Vector3((k - 2) * 0.16, 0.05 * (k % 2), -0.6), 0.0, 0.2)
		3: # puntazo desde abajo de la muñeca
			var p := _ink(n, _recta(), Vector3(-0.12, -0.34, -1.2), Vector3(0, 90, 20), Vector3(1.4, 0.07, 1))
			_trazo(n, p, 0.0, 0.07, 0.8)
		5: # tres pinceladas que se abren
			for k in 3:
				var p := _ink(n, _recta(), mano + Vector3((k - 1) * 0.3, 0.05, -0.5), Vector3(0, 90 - (k - 1) * 22, (k - 1) * 30), Vector3(0.9, 0.04, 1))
				_trazo(n, p, k * 0.02, 0.1, 0.7)
		7:
			for k in 6:
				var p := _pl(n, _tarjeta(), ROJO if k % 2 else PAPEL, mano, Vector3(0, 0, k * 40), Vector3.ONE * 0.07)
				_ir(n, p, mano, mano + Vector3(cos(k * 1.05), sin(k * 1.05), -1.5) * 0.3, 0.0, 0.25)
		8: # la seda cruza ondulando
			var p := _pl(n, _cinta("s8", func(t: float) -> Vector2: return Vector2(t - 0.5, sin(t * 11.0) * 0.12 * (0.3 + t)), 0.05, 48), ROJO, c, Vector3(20, 0, -8), Vector3.ONE * r * 0.55)
			_trazo(n, p, 0.0, 0.14, 0.8)
		10:
			var p := _ink(n, _recta(), Vector3(0.14, -0.2, -1.6), Vector3(0, 90, 0), Vector3(1.8, 0.018, 1))
			_trazo(n, p, 0.0, 0.1, 0.4)
		12: # corchetes de tinta que empujan hacia adelante
			for k in 2:
				var p := _ink(n, _arco("s12", -0.9, 0.9, 0.4, 0.07), Vector3.ZERO, Vector3(0, 0, k * 180))
				_ir(n, p, Vector3(0, -0.2, -0.8), Vector3((0.5 - k) * 0.6, -0.2, -1.6), 0.0, 0.2)
		13: # tu figura sale corriendo hacia el blanco y lo atraviesa
			for k in 3:
				var p := _ink(n, _silueta(), Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.85, [NEGRO, HUMO, NIEBLA][k])
				var y := Firma.piso(desde).y - desde.y
				_ir(n, p, Vector3(0.35, y, -0.8), Vector3(-0.1, y, -r - 0.3), k * 0.06, 0.25)
		15: # rizo de viento que avanza
			var p := _ink(n, _cinta("s15", func(t: float) -> Vector2: return Vector2.from_angle(t * 11.0) * (0.06 + 0.3 * t), 0.045, 64), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, NIEBLA)
			_trazo(n, p, 0.0, 0.2, 0.7)
			_ir(n, p, Vector3(0.16, -0.24, -0.9), Vector3(0.0, -0.16, -2.0), 0.0, 0.25)
		17:
			var p := _ink(n, _arco("s17", -0.7, 0.7, 0.5, 0.035), Vector3.ZERO, Vector3(0, 0, 90))
			_ir(n, p, Vector3(0.1, -0.5, -0.9), Vector3(0, -0.45, -1.8), 0.0, 0.2)
		18: # galón de pincel: el canto de la mano
			for s: float in [-1.0, 1.0]:
				var p := _ink(n, _recta(), c + Vector3(0, s * 0.11, 0), Vector3(0, 0, -s * 28), Vector3(0.5, 0.1, 1))
				_trazo(n, p, 0.0, 0.06)
				_ir(n, p, c + Vector3(0, s * 0.11, 0.6), c + Vector3(0, s * 0.11, -0.1), 0.0, 0.07)
		20: # surco dentado por el aire
			var p := _ink(n, _cinta("s20", func(t: float) -> Vector2: return Vector2(t, 0.06 * (1.0 if int(t * 12.0) % 2 else -1.0)), 0.035, 12), Vector3(0.15, -0.24, -0.9), Vector3(0, 90, 0), Vector3(1.5, 1, 1))
			_trazo(n, p, 0.0, 0.14, 0.6)
		22:
			var p := _pl(n, _estrella(8, 0.6), METAL, mano, Vector3(-60, 0, 0), Vector3.ONE * 0.2)
			_ir(n, p, mano, Vector3(0.05, -0.05, -1.8), 0.0, 0.22)
		23: # tres medias lunas en ronda y hojas
			for k in 3:
				var p := _ink(n, _arco("s23", -0.3, 2.6, 0.5, 0.11), c, Vector3(-35 + k * 35, 0, k * 128), Vector3.ONE * r * 0.36)
				_trazo(n, p, k * 0.09, 0.1, 0.6)
			for k in 8:
				var a := TAU * k / 8.0
				var h := _pl(n, _hoja(), HOJA, c, Vector3(0, 0, k * 45), Vector3.ONE * 0.11)
				_ir(n, h, c, c + Vector3(cos(a), sin(a) * 0.6, 0.0) * r * 0.3, 0.05, 0.45)
		25: # goterones de tinta arriba de la línea de tiro
			for k in 7:
				var p := _ink(n, _recta(), Vector3((k - 3) * 0.17, 0.25, -1.6), Vector3(0, 0, -90), Vector3(0.4, 0.035, 1))
				_trazo(n, p, absf(k - 3) * 0.025, 0.1, 0.8)
		27: # los rayos del abanico despuntan
			for k in 7:
				var p := _ink(n, _recta(), Vector3.ZERO, Vector3(0, 0, k * 30), Vector3(0.3, 0.035, 1), [LACRE[0], PAPEL[0]])
				var u := Vector3(cos(k * PI / 6), sin(k * PI / 6), 0)
				_ir(n, p, Vector3(0, -0.4, -1.3) + u * 0.15, Vector3(0, -0.4, -1.3) + u * 0.6, 0.0, 0.2)
		28: # un solo trazo de arriba abajo
			var p := _ink(n, _cinta("s28", func(t: float) -> Vector2: return Vector2(0.08 * sin(t * PI), 0.6 - 1.2 * t), 0.14, 32), c)
			_trazo(n, p, 0.0, 0.12)
	_extra(n, spec, Vector3(0.2, -0.3, -1.0))
	return n

# ---------------- proyectiles ----------------

static func _cruz(n: Node3D, m: Mesh, mat_: Material, col: Array, largo: float, pos := Vector3.ZERO) -> Node3D:
	var g := _grupo(n, pos)
	for roll: float in [30.0, 120.0]:
		var mi := _p(g, m, mat_, col)
		mi.basis = Basis(Vector3.BACK, deg_to_rad(roll)) * Basis(Vector3.UP, PI / 2.0) * Basis.from_scale(Vector3.ONE * largo)
	return g

static func _cola_tinta(n: VfxNode, largo: float, ancho: float, col: Array = TINTA) -> void:
	for roll: float in [0.0, 90.0]:
		var mi := _ink(n, _recta(), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, col)
		mi.basis = Basis(Vector3.BACK, deg_to_rad(roll)) * Basis(Vector3.UP, -PI / 2.0) * Basis.from_scale(Vector3(largo, ancho, 1))
		mi.position.z = largo * 0.55

static func proyectil(i: int, spec: SpellSpec) -> VfxNode:
	var n := Firma.nodo(spec, 0.15)
	var g := _grupo(n)
	match i:
		0: # shuriken plano girando
			_pl(g, _estrella(4, 0.34), METAL, Vector3.ZERO, Vector3(-72, 0, 0), Vector3.ONE * 0.44)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(0, age * 31.0, 0.12))
		2: # atado de clavos que da tumbos
			_pl(g, _tarjeta(), PAPEL, Vector3.ZERO, Vector3.ZERO, Vector3(0.22, 0.34, 1))
			for k in 6:
				_pl(g, _aguja(), METAL, Vector3.ZERO, Vector3(k * 31, k * 47, k * 63), Vector3(0.36, 0.7, 1))
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(age * 11.0, age * 7.0, 0))
		5: # estrella de tres puntas con cola de tinta
			_ink(g, _estrella(3, 0.28), Vector3.ZERO, Vector3(-55, 0, 0), Vector3.ONE * 0.38)
			_cola_tinta(n, 0.7, 0.05)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(0, -age * 26.0, -0.2))
		7: # cohete rojo con la mecha chispeando
			_cruz(g, _tarjeta(), _papel(), LACRE, 0.26)
			var f := _pl(g, _estrella(6, 0.25), BRASA, Vector3(0, 0, 0.18), Vector3.ZERO, Vector3.ONE * 0.1)
			n.tracks.append(func(age: float, _d: float) -> void:
				g.rotation.x = age * 9.0
				f.rotation.z = age * 40.0
				f.scale = Vector3.ONE * (0.1 + 0.05 * sin(age * 53.0)))
		10: # kunai recto con el sello flameando
			_cruz(g, _kunai(), _papel(), METAL, 0.46)
			var t := _pl(n, _tarjeta(), PAPEL, Vector3(0, -0.02, 0.36), Vector3(0, 90, 0), Vector3(0.24, 0.22, 1))
			_cola_tinta(n, 0.3, 0.012)
			n.tracks.append(func(age: float, _d: float) -> void:
				t.rotation.z = sin(age * 33.0) * 0.45
				t.position.y = sin(age * 21.0) * 0.05)
		12: # caja laqueada
			for yaw: float in [0.0, 90.0]:
				_pl(g, _estrella(3, 1.0), LACRE, Vector3.ZERO, Vector3(0, yaw, 0), Vector3.ONE * 0.28)
			_ink(g, _arco("p12", 0.0, TAU, 0.5, 0.08), Vector3.ZERO, Vector3(90, 0, 0), Vector3.ONE * 0.34)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(age * 5.0, age * 8.0, 0))
		15: # aguja envuelta en un rizo
			_cruz(n, _aguja(), _papel(), METAL, 0.55)
			var m := _cinta("p15", func(t: float) -> Vector2: return Vector2(t - 0.5, sin(t * 19.0) * 0.11 * (0.3 + t)), 0.03, 48)
			for k in 2:
				var mi := _ink(g, m, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, NIEBLA)
				mi.basis = Basis(Vector3.BACK, k * PI / 2.0) * Basis(Vector3.UP, -PI / 2.0) * Basis.from_scale(Vector3(0.8, 0.8, 1))
				mi.position.z = 0.15
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation.z = age * 28.0)
		17: # la campanilla que suena en vuelo
			for yaw: float in [0.0, 90.0]:
				_pl(g, _campana(), [Color(0.55, 0.4, 0.1), Color(0.95, 0.8, 0.35)], Vector3.ZERO, Vector3(0, yaw, 0), Vector3.ONE * 0.28)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation = Vector3(0.5, 0, sin(age * 24.0) * 0.8))
		20: # disco dentado de canto
			_pl(g, _sierra(), METAL, Vector3.ZERO, Vector3(0, 62, 0), Vector3.ONE * 0.5)
			_cola_tinta(n, 0.45, 0.03)
			n.tracks.append(func(age: float, _d: float) -> void: (g.get_child(0) as Node3D).rotation.z = -age * 38.0)
		22: # mina chata con púas
			_pl(g, _estrella(8, 0.9), METAL, Vector3.ZERO, Vector3(-75, 0, 0), Vector3.ONE * 0.3)
			_pl(g, _estrella(8, 0.25), METAL, Vector3.ZERO, Vector3(-75, 0, 0), Vector3.ONE * 0.46)
			_pl(g, _estrella(4, 1.0), BRASA, Vector3(0, 0.04, 0), Vector3(-75, 0, 0), Vector3.ONE * 0.07)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation.y = age * 7.0)
		25: # kunais cortos apuntando en picada
			g.rotation.x = -0.45
			for k in 3:
				_cruz(g, _kunai(), _papel(), METAL, 0.3, Vector3((k - 1) * 0.13, absf(k - 1) * 0.09, absf(k - 1) * 0.1))
			_cola_tinta(n, 0.55, 0.02)
		27: # medio sol de papel
			for k in 7:
				_pl(g, _esquirla(), LACRE if k % 2 else ROJO, Vector3(cos(k * PI / 6), sin(k * PI / 6), 0) * 0.13, Vector3(0, 0, k * 30 + 180), Vector3.ONE * 0.26)
			_pl(g, _estrella(10, 0.95), BRASA, Vector3(0, 0, 0.01), Vector3.ZERO, Vector3.ONE * 0.14)
			n.tracks.append(func(age: float, _d: float) -> void: g.rotation.z = age * 6.0)
		_:
			n.free()
			return null
	if spec.mastery > 0:
		_cola_tinta(n, 0.3 + 0.2 * spec.mastery, 0.012, ROJO)
	return n

# ---------------- impacto ----------------

static func impacto(i: int, spec: SpellSpec, pos: Vector3, normal: Vector3) -> VfxNode:
	if i in [2, 7, 12, 17, 22, 27]:
		return Firma.nada(spec, pos) # las bombas cuentan todo en el estallido
	var n := _en(spec, pos + normal * 0.12, -normal, 1.0)
	match i:
		0: # queda clavado, con su mancha
			_pl(n, _estrella(4, 0.34), METAL, Vector3(0, 0, 0.05), Vector3(0, 25, 20), Vector3.ONE * 0.36)
			_ink(n, _estrella(7, 0.3), Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.4)
		3: # cruz de tinta y destello blanco
			for k in 2:
				var p := _ink(n, _recta(), Vector3.ZERO, Vector3(0, 0, 40 + k * 100), Vector3(0.7, 0.09, 1))
				_trazo(n, p, k * 0.05, 0.06)
			var f := _pl(n, _estrella(4, 0.12), [Color.WHITE, Color.WHITE], Vector3(0, 0, 0.03), Vector3.ZERO, Vector3.ONE * 0.5)
			n.tracks.append(func(age: float, _d: float) -> void: f.scale = Vector3.ONE * maxf(0.001, 0.55 - age * 3.0))
		5: # asterisco de tres trazos
			for k in 3:
				var p := _ink(n, _recta(), Vector3.ZERO, Vector3(0, 0, k * 60 + 90), Vector3(0.55, 0.06, 1))
				_trazo(n, p, k * 0.035, 0.05)
		8: # dos tiras de seda que caen flotando
			for s: float in [-1.0, 1.0]:
				var p := _pl(n, _cinta("i8", func(t: float) -> Vector2: return Vector2(sin(t * 6.0) * 0.07, -t * 0.55), 0.07), ROJO)
				n.tracks.append(func(age: float, _d: float) -> void:
					p.position = Vector3(s * (0.1 + age * 0.3) + sin(age * 7.0 + s) * 0.08, 0.3 - age * 0.6, 0)
					p.rotation.z = s * 0.4 + sin(age * 5.0) * 0.5)
		10: # clavado, con el sello colgando
			_cruz(n, _kunai(), _papel(), METAL, 0.4, Vector3(0, 0, 0.14))
			var piv := _grupo(n, Vector3(0, 0, 0.3))
			_pl(piv, _tarjeta(), PAPEL, Vector3(0, -0.17, 0), Vector3(0, 0, 90), Vector3.ONE * 0.28)
			_ink(piv, _recta(), Vector3(0, -0.17, 0.005), Vector3(0, 0, 90), Vector3(0.2, 0.03, 1), LACRE)
			n.tracks.append(func(age: float, _d: float) -> void: piv.rotation.z = sin(age * 9.0) * 0.7 * maxf(0.0, 1.0 - age))
		13: # la sombra aparece detrás y lo cruza
			var fig := _ink(n, _silueta(), Vector3(0.45, -0.95, -0.5), Vector3.ZERO, Vector3.ONE * 0.95, NEGRO)
			n.tracks.append(func(age: float, _d: float) -> void: fig.visible = age < 0.25 or (age < 0.45 and int(age * 30.0) % 2 == 0))
			var p := _ink(n, _arco("i13", 2.6, 0.2, 0.55, 0.12), Vector3(0, -0.25, 0.05))
			_trazo(n, p, 0.1, 0.08)
		15: # el remolino se abre
			var p := _ink(n, _cinta("i15", func(t: float) -> Vector2: return Vector2.from_angle(t * 9.0) * t * 0.5, 0.06, 56), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, NIEBLA)
			_trazo(n, p, 0.0, 0.18)
			n.tracks.append(func(age: float, _d: float) -> void:
				p.rotation.z = -age * 8.0
				p.scale = Vector3.ONE * (0.6 + age * 1.6))
		18: # barra de tinta a la altura de la garganta, con salpicón
			var p := _ink(n, _recta(), Vector3(0, 0.15, 0), Vector3.ZERO, Vector3(0.8, 0.16, 1))
			_trazo(n, p, 0.0, 0.05)
			for k in 7:
				var q := _ink(n, _hoja(), Vector3.ZERO, Vector3(0, 0, k * 51), Vector3.ONE * (0.05 + 0.012 * (k % 3)))
				_ir(n, q, Vector3(0, 0.15, 0.02), Vector3((k - 3) * 0.13, 0.15 + 0.2 * sin(k * 2.3), 0.02), 0.04, 0.16)
		20: # raspón de sierra
			var p := _ink(n, _cinta("i20", func(t: float) -> Vector2: return Vector2(t - 0.5, 0.09 * (fposmod(t * 7.0, 1.0) - 0.5)), 0.07, 56), Vector3.ZERO, Vector3(0, 0, -30), Vector3(0.85, 1, 1))
			_trazo(n, p, 0.0, 0.14)
			_pl(n, _sierra(), METAL, Vector3(0.28, -0.16, 0.06), Vector3(0, 40, 0), Vector3.ONE * 0.24)
			VfxParticles.add(n, &"sparks", &"fisico", 0.6, 0.02, 0.4, true, Vector3.ZERO, {"dir": Vector3(-1, 0.4, 0.4), "spread": 25.0})
		23: # estallan las hojas
			for k in 12:
				var a := TAU * k / 12.0
				var h := _pl(n, _hoja(), HOJA, Vector3.ZERO, Vector3(0, 0, k * 75), Vector3.ONE * 0.12)
				var fin := Vector3(cos(a) * 0.5, sin(a) * 0.45, 0.1 * (k % 3))
				n.tracks.append(func(age: float, _d: float) -> void:
					h.position = fin * clampf(age * 4.0, 0.0, 1.0) + Vector3(sin(age * 6.0 + k) * 0.06, -age * age * 0.5, 0)
					h.rotation.z = age * 6.0 + k)
		25: # kunais clavados que llegaron de arriba
			for k in 4:
				var p := _pl(n, _kunai(), METAL, Vector3.ZERO, Vector3(0, 0, -90 + (k - 1.5) * 12), Vector3.ONE * 0.34)
				var at := Vector3((k - 1.5) * 0.15, 0.05 + 0.1 * (k % 2), 0.02 * k)
				_ir(n, p, at + Vector3(0, 1.1, 0), at, k * 0.03, 0.09)
				var s := _ink(n, _recta(), at + Vector3(0, 0.4, -0.01), Vector3(0, 0, -90), Vector3(0.45, 0.02, 1))
				_trazo(n, s, k * 0.03, 0.09, 0.7)
		28: # el sello rojo se estampa
			var s := _pl(n, _cuadro(), LACRE, Vector3(0, -0.05, 0), Vector3(0, 0, 8), Vector3.ONE * 0.5)
			var m := _ink(n, _cinta("i28", func(t: float) -> Vector2: return Vector2(0.3 * sin(t * 9.0), 0.4 - 0.8 * t), 0.1, 40), Vector3(0, -0.05, 0.02), Vector3(0, 0, 8), Vector3.ONE * 0.4, [PAPEL[0], PAPEL[0]])
			n.tracks.append(func(age: float, _d: float) -> void:
				var k := 0.4 + 0.5 * maxf(0.0, 1.0 - age * 9.0)
				s.scale = Vector3.ONE * k
				m.scale = Vector3.ONE * k * 0.8)
		_:
			return n
	_extra(n, spec, Vector3.ZERO)
	return n

# ---------------- estallidos (bombas y trampas) ----------------

## Grupo en el piso bajo la explosión; devuelve [nodo, suelo local].
static func _suelo_local(n: VfxNode) -> float:
	return Firma.piso(n.global_position).y - n.global_position.y + 0.03

static func estallido(i: int, spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	if not i in [2, 4, 7, 9, 12, 14, 17, 19, 22, 24, 27, 29]:
		return null
	var n := Firma.nuevo(spec, pos, 1.3, 0.45)
	var y := _suelo_local(n)
	var r := radio
	var acostado := Vector3(-90, 0, 0)
	match i:
		2: # los clavos salen en todas direcciones y quedan plantados
			for k in 24:
				var a := k * 2.4
				var v := Vector3(cos(a), 0, sin(a)) * r * (0.35 + 0.65 * fposmod(k * 0.37, 1.0))
				var p := _pl(n, _aguja(), METAL, Vector3.ZERO, Vector3(0, -rad_to_deg(a), -30), Vector3(0.4, 1.2, 1))
				_ir(n, p, Vector3(0, y + 0.5, 0), Vector3(v.x, y + 0.08, v.z), 0.0, 0.16)
			for k in 5:
				var b := _bocanada(n, Vector3(0, y + 0.3, 0), Vector2.ONE * r * 0.18)
				_soplar(n, b, Vector3(cos(k * 1.26), 0.3, sin(k * 1.26)) * r * 0.55 + Vector3(0, y + 0.3, 0), 2.2, 0.9)
		4: # los abrojos saltan y vuelven a caer
			for k in 16:
				var a := k * 2.4
				var at := Vector3(cos(a), 0, sin(a)) * r * sqrt((k + 0.5) / 16.0)
				var p := _pl(n, _estrella(4, 0.14), METAL, at + Vector3(0, y, 0), Vector3.ZERO, Vector3.ONE * 0.24)
				_volar(n, p, Vector3(at.x * 0.3, 3.0 + 0.8 * (k % 3), at.z * 0.3), 14.0, y)
			var aro := _ink(n, _arco("e4", 0.0, TAU, 1.0, 0.07), Vector3(0, y, 0), acostado, Vector3(r, r, 1))
			_trazo(n, aro, 0.0, 0.15)
		7: # confeti y estrella de fuego
			var f := _pl(n, _estrella(9, 0.45), BRASA, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.1)
			n.tracks.append(func(age: float, _d: float) -> void:
				f.scale = Vector3.ONE * maxf(0.001, r * sin(clampf(age / 0.18, 0.0, 1.0) * PI) * 0.9)
				f.rotation.z = age * 3.0)
			for k in 28:
				var a := k * 2.4
				var p := _pl(n, _tarjeta(), ROJO if k % 3 else PAPEL, Vector3.ZERO, Vector3(k * 29, k * 47, k * 11), Vector3.ONE * 0.13)
				_volar(n, p, Vector3(cos(a) * r * 1.3, 2.0 + 2.5 * fposmod(k * 0.29, 1.0), sin(a) * r * 1.3), 12.0, y)
			_quemar(n)
		9: # los hilos cortados latiguean y vuelan las etiquetas
			var m := _cinta("e9", func(t: float) -> Vector2: return Vector2(t, 0.16 * sin(t * 9.0) * t), 0.035, 32)
			for k in 8:
				var piv := _grupo(n, Vector3(0, y + 0.3, 0))
				piv.rotation.y = TAU * k / 8.0
				var h := _pl(piv, m, PAPEL, Vector3.ZERO, Vector3.ZERO, Vector3(r, 1.6, 1))
				n.tracks.append(func(age: float, _d: float) -> void:
					h.rotation = Vector3(sin(age * 14.0 + k) * 1.2 * maxf(0.0, 1.0 - age), 0, sin(age * 11.0 + k) * 0.35))
				var t := _pl(n, _tarjeta(), LACRE, Vector3(cos(TAU * k / 8.0) * r * 0.5, y + 0.4, -sin(TAU * k / 8.0) * r * 0.5), Vector3.ZERO, Vector3.ONE * 0.2)
				_volar(n, t, Vector3(cos(k * 1.7), 3.2, sin(k * 1.7)), 9.0, y)
		12: # enso: un aro de tinta de un solo trazo, y el anillo que corre
			for k in 2:
				var aro := _ink(n, _arco("e12", 0.3 + k, TAU - 0.15 + k, 1.0, 0.24 - k * 0.14), Vector3(0, y + k * 0.3, 0), acostado, Vector3.ONE)
				_trazo(n, aro, k * 0.06, 0.18)
				n.tracks.append(func(age: float, _d: float) -> void:
					var s := r * clampf(0.35 + age * 4.0 - k * 0.2, 0.05, 1.0)
					aro.scale = Vector3(s, s, 1))
		14: # la red se levanta y se cierra
			var m := _cinta("e14", func(t: float) -> Vector2: return Vector2(cos(t * PI * 0.5), sin(t * PI * 0.5)), 0.035, 20)
			for k in 10:
				var piv := _grupo(n, Vector3(0, y, 0))
				piv.rotation.y = TAU * k / 10.0
				var h := _pl(piv, m, PAPEL, Vector3.ZERO, Vector3.ZERO, Vector3(r, 1.0, 1))
				_trazo(n, h, 0.0, 0.22)
				n.tracks.append(func(age: float, _d: float) -> void:
					var c := clampf((age - 0.25) * 3.0, 0.0, 1.0)
					h.scale = Vector3(r * (1.0 - 0.45 * c), 1.0 + 0.8 * c, 1))
			for alto: float in [0.25, 0.65]:
				var aro := _pl(n, _arco("e14a", 0.0, TAU, 1.0, 0.03), PAPEL, Vector3(0, y + alto, 0), acostado, Vector3(r * 0.9, r * 0.9, 1))
				_trazo(n, aro, alto * 0.25, 0.15)
		17: # ondas: arcos quebrados uno tras otro
			for k in 3:
				for j in 3:
					var aro := _ink(n, _arco("e17", 0.0, 1.5, 1.0, 0.07), Vector3(0, y + 0.1 + k * 0.28, 0), Vector3(-90, j * 120 + k * 40, 0))
					n.tracks.append(func(age: float, _d: float) -> void:
						var t := clampf((age - k * 0.12) * 2.8, 0.0, 1.0)
						aro.visible = t > 0.0 and t < 1.0
						aro.scale = Vector3.ONE * maxf(0.01, r * t))
		19: # sables de tinta brotan del círculo
			for k in 14:
				var a := TAU * k / 14.0
				var rr := r * (0.92 if k % 2 == 0 else 0.55)
				var p := _ink(n, _kunai(), Vector3.ZERO, Vector3(0, -rad_to_deg(a) + 90, 90), Vector3.ONE * 0.001, NEGRO)
				var alto := 0.9 + 0.5 * (k % 3)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf((age - k * 0.012) * 8.0, 0.0, 1.0)
					p.scale = Vector3(maxf(0.001, alto * t), 0.9, 1)
					p.position = Vector3(cos(a) * rr, y + alto * t * 0.45, sin(a) * rr))
			var aro := _ink(n, _arco("e19", 0.0, TAU, 1.0, 0.18), Vector3(0, y, 0), acostado, Vector3(r, r, 1), NEGRO)
			_trazo(n, aro, 0.0, 0.1)
		22: # surtidor de esquirlas y grietas de tinta
			for k in 26:
				var a := k * 2.4
				var p := _pl(n, _esquirla(), METAL, Vector3(0, y, 0), Vector3(0, k * 23, k * 41), Vector3.ONE * (0.14 + 0.04 * (k % 3)))
				_volar(n, p, Vector3(cos(a) * r * 0.9 * fposmod(k * 0.31, 1.0), 3.5 + 2.5 * fposmod(k * 0.53, 1.0), sin(a) * r * 0.9 * fposmod(k * 0.31, 1.0)), 15.0, y)
			var m := _cinta("e22", func(t: float) -> Vector2: return Vector2(t, 0.09 * sin(t * 13.0) * t), 0.09, 24)
			for k in 7:
				var g := _ink(n, m, Vector3(0, y, 0), Vector3(-90, k * 51, 0), Vector3(r, 1, 1))
				_trazo(n, g, 0.0, 0.12)
		24: # el resorte salta en hélice
			var m := _cinta("e24", func(t: float) -> Vector2: return Vector2(cos(t * TAU) , t * 0.22), 0.03, 32)
			for k in 8:
				for s: float in [0.0, 180.0]:
					var h := _pl(n, m, METAL, Vector3.ZERO, Vector3(0, s + k * 45, 0), Vector3(1, 1, 1))
					n.tracks.append(func(age: float, _d: float) -> void:
						var t := clampf(age * 4.0, 0.0, 1.0)
						var rr := r * (1.0 - 0.09 * k)
						h.position = Vector3(0, y + k * 0.24 * t * (1.0 + 0.3 * sin(age * 18.0) * maxf(0.0, 1.0 - age)), 0)
						h.scale = Vector3(rr, 1, rr))
		27: # amanece: medio sol que sube y rayos de pincel
			var sol := _grupo(n, Vector3(0, y, 0))
			var cam := n.get_viewport().get_camera_3d()
			if cam: # el disco mira a quien lo ve
				var d := cam.global_position - n.global_position
				sol.rotation.y = atan2(d.x, d.z)
			var disco := _pl(sol, _estrella(24, 0.97), LACRE, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * r)
			for k in 9:
				var u := Vector3(cos(PI * (k + 0.5) / 9.0), sin(PI * (k + 0.5) / 9.0), 0)
				var ray := _ink(sol, _recta(), u * r * 0.75, Vector3(0, 0, 180.0 * (k + 0.5) / 9.0), Vector3(r * 0.45, 0.14, 1), [LACRE[0], PAPEL[0]])
				_trazo(n, ray, 0.15, 0.2)
			n.tracks.append(func(age: float, _d: float) -> void:
				var t := clampf(age / 0.3, 0.0, 1.0)
				disco.position.y = lerpf(-r * 0.5, 0.0, t)
				disco.set_instance_shader_parameter(&"quema", maxf(0.0, age - 0.7)))
			var borde := _ink(n, _arco("e27", 0.0, TAU, 1.0, 0.06), Vector3(0, y, 0), acostado, Vector3(r, r, 1), [LACRE[0], PAPEL[0]])
			_trazo(n, borde, 0.0, 0.3)
		29: # las cadenas disparan en arco hacia el centro
			for k in 8:
				var a := TAU * k / 8.0
				for j in 9:
					var t := j / 9.0
					var e := _pl(n, _eslabon(), METAL, Vector3.ZERO, Vector3((j % 2) * 80, -rad_to_deg(a), 55.0 - j * 14.0), Vector3.ONE * 0.22)
					var fin := Vector3(cos(a) * r * (1.0 - t * 0.85), y + sin(t * PI * 0.75) * 1.4, sin(a) * r * (1.0 - t * 0.85))
					n.tracks.append(func(age: float, _d: float) -> void:
						e.visible = age > j * 0.022
						e.position = fin + Vector3(0, sin(age * 30.0 + j) * 0.04 * maxf(0.0, 1.0 - age), 0))
	_extra(n, spec, Vector3(0, y + 0.6, 0))
	return n

## El fuego del petardo deja el papel con brasa.
static func _quemar(n: VfxNode) -> void:
	var papeles := n.get_children().filter(func(c: Node) -> bool: return c is MeshInstance3D)
	n.tracks.append(func(age: float, _d: float) -> void:
		for c: MeshInstance3D in papeles:
			c.set_instance_shader_parameter(&"quema", clampf(age - 0.6, 0.0, 0.7)))

# ---------------- trampas armadas ----------------

static func zona(i: int, spec: SpellSpec) -> VfxNode:
	if not i in [4, 9, 14, 19, 24, 29]:
		return null
	var n := Firma.nodo(spec, 0.25)
	var r := maxf(spec.radius, 0.5)
	var acostado := Vector3(-90, 0, 0)
	var borde := _arco("z_borde", 0.0, 0.35, 1.0, 0.035)
	match i:
		4: # abrojos sembrados
			for k in 20:
				var a := k * 2.4
				var at := Vector3(cos(a), 0, sin(a)) * r * sqrt((k + 0.5) / 20.0)
				_pl(n, _estrella(4, 0.14), METAL, at + Vector3(0, 0.05, 0), Vector3(-90 + (k % 3) * 8, k * 37, 0), Vector3.ONE * 0.22)
				_pl(n, _esquirla(), METAL, at + Vector3(0, 0.1, 0), Vector3(0, k * 71, 90), Vector3(0.13, 0.12, 1))
		9: # dos estacas e hilos tensos con etiquetas que se hamacan
			for k in 4:
				var a := PI * k / 4.0
				var u := Vector3(cos(a), 0, sin(a))
				for s: float in [-1.0, 1.0]:
					_pl(n, _esquirla(), PAPEL, u * s * r + Vector3(0, 0.2, 0), Vector3(0, 0, -90), Vector3(0.4, 0.3, 1))
				var h := _pl(n, _recta(), PAPEL, Vector3(0, 0.3 + 0.03 * k, 0), Vector3(0, -rad_to_deg(a), 0), Vector3(r * 2.0, 0.012, 1))
				var t := _pl(n, _tarjeta(), LACRE, u * r * 0.55, Vector3(0, -rad_to_deg(a), 90), Vector3.ONE * 0.16)
				n.tracks.append(func(age: float, _d: float) -> void:
					h.position.y = 0.3 + 0.03 * k + 0.006 * sin(age * 24.0 + k)
					t.position.y = 0.2
					t.rotation.z = PI / 2 + sin(age * 2.5 + k) * 0.25)
		14: # red tendida con espinas
			for k in 5:
				var x := (k - 2) * 0.38 * r
				var largo := 2.0 * sqrt(maxf(0.0, r * r - x * x))
				_pl(n, _recta(), PAPEL, Vector3(x, 0.05, 0), Vector3(-90, 90, 0), Vector3(largo, 0.03, 1))
				_pl(n, _recta(), PAPEL, Vector3(0, 0.06, x), acostado, Vector3(largo, 0.03, 1))
				for j in 3:
					_pl(n, _esquirla(), METAL, Vector3(x, 0.14, (j - 1) * 0.38 * r), Vector3(0, j * 70 + k * 40, 90), Vector3(0.18, 0.14, 1))
		19: # enso en el piso con sombras que asoman
			var aro := _ink(n, _arco("z19", 0.25, TAU - 0.1, 1.0, 0.16), Vector3(0, 0.03, 0), acostado, Vector3(r, r, 1))
			_trazo(n, aro, 0.0, 0.5)
			var piv := _grupo(n)
			for k in 5:
				var a := TAU * k / 5.0
				_ink(piv, _kunai(), Vector3(cos(a), 0.0, sin(a)) * r * 0.75 + Vector3(0, 0.2, 0), Vector3(0, -rad_to_deg(a) + 90, 90), Vector3(0.45, 0.6, 1), NEGRO)
			n.tracks.append(func(age: float, _d: float) -> void:
				piv.rotation.y = age * 0.7
				piv.position.y = 0.06 * sin(age * 2.0))
		24: # alambre enroscado al ras
			var esp := _pl(n, _cinta("z24", func(t: float) -> Vector2: return Vector2.from_angle(t * TAU * 4.0) * (0.12 + 0.86 * t), 0.02, 160), METAL, Vector3(0, 0.05, 0), acostado, Vector3(r, r, 1))
			_trazo(n, esp, 0.0, 0.5)
			for k in 4:
				var a := TAU * k / 4.0 + 0.6
				_pl(n, _esquirla(), PAPEL, Vector3(cos(a) * r, 0.14, sin(a) * r), Vector3(0, 0, -90), Vector3(0.28, 0.2, 1))
			_pl(n, _estrella(6, 0.4), LACRE, Vector3(0, 0.07, 0), acostado, Vector3.ONE * 0.3)
		29: # cadenas tendidas con sus estacas
			for k in 8:
				var a := TAU * k / 8.0
				for j in 6:
					var rr := r * (j + 1.3) / 7.3
					_pl(n, _eslabon(), METAL, Vector3(cos(a) * rr, 0.06, sin(a) * rr), Vector3(-90 + (j % 2) * 65, -rad_to_deg(a), 0), Vector3.ONE * r * 0.13)
				_pl(n, _esquirla(), METAL, Vector3(cos(a) * r, 0.15, sin(a) * r), Vector3(0, 0, -90), Vector3(0.3, 0.3, 1))
	# Radio real de disparo, marcado con cuatro rayitas.
	for k in 4:
		_ink(n, borde, Vector3(0, 0.025, 0), Vector3(-90, k * 90, 0), Vector3(r, r, 1))
	for k in spec.mastery:
		_pl(n, _tarjeta(), PAPEL, Vector3(cos(k * 2.1) * r * 0.5, 0.04, sin(k * 2.1) * r * 0.5), Vector3(-90, k * 60, 0), Vector3.ONE * 0.22)
	return n

# ---------------- velos ----------------

static func pulso(i: int, spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	if not i in [1, 6, 16, 21, 26]:
		return null
	var n := Firma.nuevo(spec, Firma.piso(pos), 1.8, 0.7)
	var cam := n.get_viewport().get_camera_3d()
	if cam:
		n.global_basis = Firma.rumbo(-cam.global_basis.z)
	var r := radio
	match i:
		1: # cortina: un telón de bocanadas que se levanta delante
			for k in 11:
				var a := (k - 5) * 0.27
				var base := Vector3(sin(a) * r * 0.8, 0.25, -cos(a) * r * 0.8)
				var b := _bocanada(n, base, Vector2(0.42, 0.55))
				_soplar(n, b, base + Vector3(0, 1.1 + 0.3 * (k % 2), 0), 1.7, 1.7, absf(k - 5) * 0.02)
				var b2 := _bocanada(n, base * 1.15, Vector2(0.4, 0.4))
				_soplar(n, b2, base * 1.15 + Vector3(0, 0.5, 0), 1.6, 1.6, 0.1)
		6: # tu silueta queda repetida y se borra
			for k in 3:
				var fig := _ink(n, _silueta(), Vector3((k - 1) * 0.5, 0, -1.4 - k * 0.55), Vector3.ZERO, Vector3.ONE, [NEGRO, HUMO, NIEBLA][k])
				n.tracks.append(func(age: float, _d: float) -> void:
					fig.set_instance_shader_parameter(&"cola", maxf(0.0, 2.0 - (age - 0.15 * k) * 2.2))
					fig.set_instance_shader_parameter(&"avance", 1.0))
				var b := _bocanada(n, fig.position + Vector3(0, 0.3, 0), Vector2(0.3, 0.3))
				_soplar(n, b, fig.position + Vector3(0, 0.9, 0), 2.0, 1.1, 0.2 + 0.1 * k)
		16: # bancos de niebla al ras que corren hacia afuera
			for k in 12:
				var a := TAU * k / 12.0
				var b := _bocanada(n, Vector3(cos(a) * 0.6, 0.3, sin(a) * 0.6), Vector2(0.7, 0.24), NIEBLA)
				_soplar(n, b, Vector3(cos(a) * r, 0.26, sin(a) * r), 1.9, 1.7)
		21: # manto: ceniza que cae en columna, con bordes en brasa
			for k in 40:
				var a := k * 2.4
				var rr := r * (0.35 + 0.65 * fposmod(k * 0.37, 1.0))
				var p := _pl(n, _esquirla(), HUMO, Vector3.ZERO, Vector3(k * 31, k * 53, k * 17), Vector3.ONE * (0.07 + 0.02 * (k % 3)))
				p.set_instance_shader_parameter(&"quema", 0.2)
				n.tracks.append(func(age: float, _d: float) -> void:
					p.position = Vector3(cos(a + age) * rr, maxf(0.04, 2.3 + fposmod(k * 0.71, 0.8) - age * 2.0), sin(a + age) * rr)
					p.rotation.x = age * 3.0 + k)
			for k in 4:
				var b := _bocanada(n, Vector3(cos(k * 1.57) * r * 0.6, 2.1, sin(k * 1.57) * r * 0.6), Vector2(0.55, 0.3))
				_soplar(n, b, Vector3(cos(k * 1.57) * r * 0.7, 1.2, sin(k * 1.57) * r * 0.7), 1.6, 1.6)
		26: # plumas negras que se cierran por arriba y apagan la luna
			for k in 30:
				var a := k * 2.4
				var p := _ink(n, _pluma(), Vector3.ZERO, Vector3.ZERO, Vector3.ONE * (0.3 + 0.08 * (k % 3)), NEGRO)
				n.tracks.append(func(age: float, _d: float) -> void:
					var t := clampf(age * 1.3 - fposmod(k * 0.13, 0.4), 0.0, 1.0)
					var ang := a + age * 3.0
					var rr := r * (1.0 - t * 0.75)
					p.position = Vector3(cos(ang) * rr, 0.2 + sin(t * PI * 0.5) * 2.4, sin(ang) * rr)
					p.rotation = Vector3(-PI / 2 * t, -ang, 0.4))
			var luna := _ink(n, _arco("u26", 1.1, 5.2, 0.45, 0.16), Vector3(0, 2.3, -1.6))
			_trazo(n, luna, 0.0, 0.4)
			n.tracks.append(func(age: float, _d: float) -> void: luna.set_instance_shader_parameter(&"cola", maxf(0.0, 2.0 - (age - 0.9) * 3.0)))
	_extra(n, spec, Vector3(0, 1.0, -1.2))
	return n

# ---------------- Reflejo de luna (barrera) ----------------

static func escudo(i: int, spec: SpellSpec) -> VfxNode:
	if i != 11:
		return null
	var n := Firma.nodo(spec, 0.3)
	var r := maxf(spec.radius, 0.6)
	var ronda := _grupo(n)
	var lunas: Array[Node3D] = []
	for k in 3:
		var piv := _grupo(ronda)
		piv.rotation.y = TAU * k / 3.0
		lunas.append(piv)
		_ink(piv, _arco("x11", 1.3, 4.9, 0.3, 0.13), Vector3(0, -0.1 + 0.12 * k, r), Vector3.ZERO, Vector3.ONE, [NIEBLA[0], PAPEL[0]])
	var aro := _ink(n, _arco("x11a", 0.0, TAU, 1.0, 0.025), Vector3(0, -0.95, 0), Vector3(-90, 0, 0), Vector3(r, r, 1))
	_trazo(n, aro, 0.0, 0.4)
	for k in spec.mastery:
		_pl(ronda, _tarjeta(), PAPEL, Vector3(cos(k * 2.1) * r, -0.5, sin(k * 2.1) * r), Vector3(0, -k * 120, 90), Vector3.ONE * 0.18)
	n.tracks.append(func(age: float, _d: float) -> void: ronda.rotation.y = age * 1.6)
	n.set_meta(&"fuerza", func(ratio: float) -> void:
		for k in 3:
			lunas[k].visible = ratio > k / 3.0)
	return n

static func golpe_escudo(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	if i != 11:
		return null
	var n := Firma.nuevo(spec, pos, 0.35, 0.2)
	var cam := n.get_viewport().get_camera_3d()
	if cam:
		n.global_basis = cam.global_basis.orthonormalized()
	var p := _ink(n, _arco("g11", 1.0, 5.3, 0.3, 0.1), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, [PAPEL[0], NIEBLA[0]])
	_trazo(n, p, 0.0, 0.08)
	return n

static func rotura(i: int, spec: SpellSpec, pos: Vector3) -> VfxNode:
	if i != 11:
		return null
	var n := Firma.nuevo(spec, pos, 1.0, 0.4)
	var y := Firma.piso(pos).y - pos.y
	for k in 18:
		var a := k * 2.4
		var p := _pl(n, _esquirla(), PAPEL, Vector3(cos(a), 0, sin(a)) * maxf(spec.radius, 0.6), Vector3(0, k * 23, k * 41), Vector3.ONE * 0.24)
		_volar(n, p, Vector3(cos(a) * 1.5, 1.5 + (k % 3), sin(a) * 1.5), 10.0, y + 0.03)
	return n

static func rayo(_i: int, _spec: SpellSpec, _desde: Vector3, _hasta: Vector3) -> VfxNode:
	return null

static func haz(_i: int, _spec: SpellSpec) -> VfxNode:
	return null

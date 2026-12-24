class_name KitFallback
## Sustitutos procedurales de las piezas del kit (mismas medidas) y piezas propias: tarima, gradas, grieta.

const STONE := &"piedra_tallada"
const DARK := &"ladrillo_oscuro"

var _tools: Dictionary = {}
var _shapes: Array = []
var _rng := RandomNumberGenerator.new()

static func box_points(c: Vector3, s: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in 8:
		out.append(c + Vector3(s.x * (0.5 if i & 1 else -0.5), s.y * (0.5 if i & 2 else -0.5), s.z * (0.5 if i & 4 else -0.5)))
	return out

static func make(id: StringName) -> Dictionary:
	var k := KitFallback.new()
	k._rng.seed = hash(id)
	k._build(id)
	var mesh := ArrayMesh.new()
	for mat: StringName in k._tools:
		var st: SurfaceTool = k._tools[mat]
		st.generate_tangents()
		st.commit(mesh)
		var i := mesh.get_surface_count() - 1
		mesh.surface_set_name(i, mat)
		mesh.surface_set_material(i, MaterialLibrary.get_material(mat))
	return {"meshes": [[mesh, Transform3D.IDENTITY]] if mesh.get_surface_count() else [], "shapes": k._shapes}

func _st(mat: StringName) -> SurfaceTool:
	if not _tools.has(mat):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tools[mat] = st
	return _tools[mat]

## Triángulo con UV de caja (1 UV = 2 m). Orden antihorario visto desde fuera.
func tri(mat: StringName, a: Vector3, b: Vector3, c: Vector3, ao: float = 1.0) -> void:
	var st := _st(mat)
	var n := (b - a).cross(c - a).normalized()
	var an := n.abs()
	for v: Vector3 in [a, c, b]:
		var uv := Vector2(v.x, v.z) if an.y >= maxf(an.x, an.z) else (Vector2(v.z, -v.y) if an.x > an.z else Vector2(v.x, -v.y))
		st.set_normal(n)
		st.set_uv(uv * 0.5)
		st.set_color(Color(ao, 0, 0, 0))
		st.add_vertex(v)

func quad(mat: StringName, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ao: float = 1.0) -> void:
	tri(mat, a, b, c, ao)
	tri(mat, a, c, d, ao)

func box(c: Vector3, s: Vector3, mat: StringName = STONE, basis: Basis = Basis.IDENTITY, ao: float = 1.0) -> void:
	var p := box_points(Vector3.ZERO, s)
	for i in 8:
		p[i] = c + basis * p[i]
	for f: Array in [[0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5], [4, 5, 7, 6], [0, 2, 3, 1]]:
		quad(mat, p[f[0]], p[f[1]], p[f[2]], p[f[3]], ao)

func solid(c: Vector3, s: Vector3) -> void:
	_shapes.append([box_points(c, s), false])

## Tronco de cono vertical (base en y).
func cyl(c: Vector3, r0: float, r1: float, h: float, mat: StringName = STONE, seg: int = 8, cap: bool = true) -> void:
	for i in seg:
		var a := Vector3(cos(TAU * i / seg), 0, sin(TAU * i / seg))
		var b := Vector3(cos(TAU * (i + 1) / seg), 0, sin(TAU * (i + 1) / seg))
		var up := Vector3(0, h, 0)
		quad(mat, c + b * r0, c + a * r0, c + a * r1 + up, c + b * r1 + up)
		if cap and r1 > 0.001:
			tri(mat, c + up, c + b * r1 + up, c + a * r1 + up)

## Sillería: hiladas de bloques con juntas sobre un fondo oscuro.
func blocks(x0: float, x1: float, y0: float, y1: float, depth: float, course: float = 0.55, z: float = 0.0) -> void:
	box(Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z), Vector3(x1 - x0, y1 - y0, depth - 0.12), DARK, Basis.IDENTITY, 0.6)
	var rows := maxi(1, roundi((y1 - y0) / course))
	var h := (y1 - y0) / rows
	for r in rows:
		var x := x0
		while x < x1 - 0.01:
			var w := _rng.randf_range(0.6, 1.3)
			if x1 - x - w < 0.45:
				w = x1 - x
			box(Vector3(x + w * 0.5, y0 + h * (r + 0.5), z), Vector3(w - 0.025, h - 0.025, depth + _rng.randf_range(-0.03, 0.02)))
			x += w

func rubble(c: Vector3, rx: float, rz: float, n: int, size: float, mat: StringName = STONE) -> void:
	for i in n:
		var d := _rng.randf()
		var a := _rng.randf() * TAU
		var s := _rng.randf_range(0.4, 1.0) * size * (1.2 - d * 0.6)
		var p := c + Vector3(cos(a) * rx * d, s * 0.3, sin(a) * rz * d)
		box(p, Vector3(s * 1.4, s * 0.8, s), mat, Basis.from_euler(Vector3(_rng.randf() - 0.5, _rng.randf() * TAU, _rng.randf() - 0.5)))

static func arch(u: float) -> float:
	return 1.8 * sqrt(maxf(0.0, 1.0 - pow(absf(u) / 2.0, 1.7)))

func _vault() -> void:
	var n := 10
	var h := func(x: float, z: float) -> Vector3:
		return Vector3(x, 3.2 + arch(minf(absf(x), absf(z))), z)
	for i in n:
		for j in n:
			var x := -2.0 + 4.0 * i / n
			var z := -2.0 + 4.0 * j / n
			var s := 4.0 / n
			# Visto desde abajo.
			quad(DARK if (i + j) % 7 == 3 else STONE, h.call(x, z), h.call(x, z + s), h.call(x + s, z + s), h.call(x + s, z), 0.8)
	# Nervios diagonales y de borde: ocultan la arista y dan la lectura gótica.
	for q in 4:
		var dir := Vector3(1 if q & 1 else -1, 0, 1 if q & 2 else -1)
		for i in 8:
			var a: Vector3 = h.call(dir.x * i / 4.0, dir.z * i / 4.0)
			var b: Vector3 = h.call(dir.x * (i + 1) / 4.0, dir.z * (i + 1) / 4.0)
			box((a + b) * 0.5 - Vector3(0, 0.04, 0), Vector3(0.16, 0.16, a.distance_to(b) + 0.03), STONE, Basis.looking_at(b - a))
	for q in 4:
		var turn := Basis(Vector3.UP, q * PI * 0.5)
		for i in 10:
			var x0 := -2.0 + i * 0.4
			var a := Vector3(x0, 3.2 + arch(x0), -1.9)
			var b := Vector3(x0 + 0.4, 3.2 + arch(x0 + 0.4), -1.9)
			box(turn * ((a + b) * 0.5 - Vector3(0, 0.05, 0)), Vector3(0.2, 0.2, a.distance_to(b) + 0.03), STONE, turn * Basis.looking_at(b - a))
	cyl(Vector3(0, 4.75, 0), 0.1, 0.3, 0.25)

func _build(id: StringName) -> void:
	match id:
		&"muro", &"muro_danado", &"muro_arco_ciego":
			blocks(-2, 2, 0, 5, 0.6)
			box(Vector3(0, 0.2, 0), Vector3(4, 0.4, 0.74))
			box(Vector3(0, 3.0, 0), Vector3(4, 0.4, 0.72))
			solid(Vector3(0, 2.5, 0), Vector3(4, 5, 0.6))
			if id == &"muro_danado":
				rubble(Vector3(-0.3, 0, -0.5), 1.2, 0.3, 14, 0.3)
		&"muro_puerta":
			for k: float in [-1.0, 1.0]:
				blocks(minf(k * 1.2, k * 2.0), maxf(k * 1.2, k * 2.0), 0, 5, 0.6)
				solid(Vector3(k * 1.6, 2.5, 0), Vector3(0.8, 5, 0.6))
				box(Vector3(k * 1.3, 1.6, 0), Vector3(0.3, 3.2, 0.8))
			blocks(-1.2, 1.2, 3.2, 5, 0.6)
			box(Vector3(0, 3.35, 0), Vector3(2.9, 0.3, 0.82))
			solid(Vector3(0, 4.1, 0), Vector3(2.4, 1.8, 0.6))
		&"pilar", &"pilar_roto":
			var h := 5.0 if id == &"pilar" else 2.2
			box(Vector3(0, 0.25, 0), Vector3(1.4, 0.5, 1.4))
			cyl(Vector3(0, 0.5, 0), 0.5, 0.45, h - 0.5, STONE, 8)
			if id == &"pilar":
				box(Vector3(0, 4.75, 0), Vector3(1.3, 0.5, 1.3))
			else:
				rubble(Vector3(0.9, 0, 0.3), 1.0, 1.0, 12, 0.35)
			solid(Vector3(0, h * 0.5, 0), Vector3(1.0, h, 1.0))
		&"esquina":
			blocks(-0.45, 0.45, 0, 5, 0.9, 0.62)
			solid(Vector3(0, 2.5, 0), Vector3(0.9, 5, 0.9))
		&"piso_a", &"piso_b", &"piso_runas", &"piso_roto":
			box(Vector3(0, -0.2, 0), Vector3(3.99, 0.14, 3.99), DARK, Basis.IDENTITY, 0.6)
			var n := 3 if id != &"piso_b" else 4
			var s := 4.0 / n
			for i in n:
				for j in n:
					var drop := _rng.randf_range(0.0, 0.07) if id == &"piso_roto" else _rng.randf_range(0.0, 0.012)
					box(Vector3(-2 + s * (i + 0.5), -0.1 - drop, -2 + s * (j + 0.5)), Vector3(s - 0.03, 0.2, s - 0.03), &"losa")
			if id == &"piso_runas":
				for i in 24:
					box(Vector3(cos(TAU * i / 24.0) * 1.4, 0.0, sin(TAU * i / 24.0) * 1.4), Vector3(0.25, 0.012, 0.07), &"runa", Basis(Vector3.UP, -TAU * i / 24.0 + PI * 0.5))
			solid(Vector3(0, -0.15, 0), Vector3(4, 0.3, 4))
		&"techo_boveda":
			_vault()
		&"techo_plano":
			box(Vector3(0, 5.1, 0), Vector3(4, 0.2, 4), STONE, Basis.IDENTITY, 0.7)
			for z: float in [-1.0, 1.0]:
				box(Vector3(0, 4.86, z), Vector3(4, 0.28, 0.26), &"madera_viga")
		&"arco_4m":
			for k: float in [-1.0, 1.0]:
				box(Vector3(k * 1.82, 2.5, 0), Vector3(0.36, 5, 0.65))
				solid(Vector3(k * 1.82, 2.5, 0), Vector3(0.36, 5, 0.6))
			for i in 12:
				var a := Vector3(-1.64 + i * 3.28 / 12, 3.2 + 1.3 * sqrt(maxf(0, 1 - pow(absf(-1.64 + i * 3.28 / 12) / 1.66, 1.7))), 0)
				var x2 := -1.64 + (i + 1) * 3.28 / 12
				var b := Vector3(x2, 3.2 + 1.3 * sqrt(maxf(0, 1 - pow(absf(x2) / 1.66, 1.7))), 0)
				box((a + b) * 0.5, Vector3(0.6, 0.35, a.distance_to(b)), STONE, Basis.looking_at(b - a, Vector3.BACK))
				box(Vector3((a.x + b.x) * 0.5, (maxf(a.y, b.y) + 5.0) * 0.5, 0), Vector3(0.28, maxf(0.05, 5.0 - maxf(a.y, b.y)), 0.45), DARK)
		&"escalera":
			for i in 10:
				box(Vector3(0, 0.1 * (i + 1), 2.0 - 0.4 * (i + 0.5)), Vector3(3.9, 0.2 * (i + 1), 0.42), &"losa")
			var p := PackedVector3Array()
			for x: float in [-2.0, 2.0]:
				p.append_array([Vector3(x, 0, 2), Vector3(x, 0, -2), Vector3(x, 2, -2)])
			_shapes.append([p, false])
		&"baranda":
			for i in 9:
				cyl(Vector3(-1.8 + i * 0.45, 0, 0), 0.09, 0.06, 0.9, STONE, 6)
			box(Vector3(0, 1.0, 0), Vector3(4, 0.18, 0.34))
			solid(Vector3(0, 0.55, 0), Vector3(4, 1.1, 0.4))
		&"reja":
			for i in 9:
				cyl(Vector3(-1.1 + i * 0.275, 0, 0), 0.035, 0.035, 3.3, &"hierro", 5)
			for y: float in [0.5, 1.8, 3.0]:
				box(Vector3(0, y, 0), Vector3(2.4, 0.09, 0.09), &"hierro")
		&"sarcofago":
			box(Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 2.3))
			box(Vector3(0, 0.08, 0), Vector3(1.4, 0.16, 2.5))
			solid(Vector3(0, 0.5, 0), Vector3(1.3, 1.0, 2.4))
		&"sarcofago_tapa":
			box(Vector3(0, 0.1, 0), Vector3(1.32, 0.2, 2.42))
			box(Vector3(0, 0.26, 0), Vector3(0.7, 0.16, 1.9))
		&"losa_tumba":
			box(Vector3(0, 0.7, 0), Vector3(0.9, 1.4, 0.18), STONE, Basis(Vector3.BACK, 0.08))
			box(Vector3(0, 0.08, 0.3), Vector3(1.0, 0.16, 0.9))
		&"estatua_guardian", &"estatua_llorona":
			box(Vector3(0, 0.4, 0), Vector3(1.2, 0.8, 1.2))
			cyl(Vector3(0, 0.8, 0), 0.55, 0.3, 1.7, STONE, 8)
			box(Vector3(0, 2.3, 0), Vector3(0.95, 0.35, 0.45))
			cyl(Vector3(0, 2.45, 0.0 if id == &"estatua_guardian" else -0.1), 0.24, 0.2, 0.45, STONE, 7)
			if id == &"estatua_guardian":
				box(Vector3(0, 1.6, -0.42), Vector3(0.14, 2.0, 0.08), &"hierro")
				box(Vector3(0, 2.1, -0.42), Vector3(0.6, 0.1, 0.1), &"hierro")
			solid(Vector3(0, 1.4, 0), Vector3(1.1, 2.8, 1.1))
		&"altar":
			box(Vector3(0, 0.17, 0), Vector3(3.0, 0.34, 2.1))
			box(Vector3(0, 0.7, 0), Vector3(2.0, 0.75, 0.8))
			box(Vector3(0, 1.14, 0), Vector3(2.34, 0.18, 1.12))
			box(Vector3(0, 0.7, -0.41), Vector3(1.3, 0.1, 0.02), &"runa")
			solid(Vector3(0, 0.62, 0), Vector3(2.34, 1.24, 1.12))
		&"brasero":
			cyl(Vector3(0, 0.7, 0), 0.15, 0.48, 0.38, &"hierro", 10, false)
			for i in 3:
				var a := TAU * i / 3.0
				box(Vector3(cos(a) * 0.26, 0.38, sin(a) * 0.26), Vector3(0.07, 0.8, 0.07), &"hierro", Basis.from_euler(Vector3(-sin(a) * 0.3, 0, cos(a) * 0.3)))
			rubble(Vector3(0, 0.92, 0), 0.32, 0.32, 14, 0.12, &"brasa")
			solid(Vector3(0, 0.55, 0), Vector3(0.9, 1.1, 0.9))
		&"antorcha":
			box(Vector3(0, -0.05, -0.02), Vector3(0.14, 0.45, 0.04), &"hierro")
			box(Vector3(0, -0.02, -0.14), Vector3(0.04, 0.04, 0.22), &"hierro")
			box(Vector3(0, 0.05, -0.25), Vector3(0.07, 0.62, 0.07), &"madera_viga", Basis(Vector3.RIGHT, -0.16))
			cyl(Vector3(0, 0.3, -0.3), 0.06, 0.09, 0.14, &"cuero", 7)
		&"candelabro":
			cyl(Vector3(0, 0, 0), 0.2, 0.03, 0.2, &"hierro")
			cyl(Vector3(0, 0.2, 0), 0.025, 0.025, 1.4, &"hierro", 6)
			box(Vector3(0, 1.55, 0), Vector3(0.6, 0.04, 0.04), &"hierro")
			for x: float in [-0.28, 0.0, 0.28]:
				cyl(Vector3(x, 1.57, 0), 0.03, 0.03, 0.22, &"cera", 6)
				cyl(Vector3(x, 1.8, 0), 0.02, 0.0, 0.07, &"llama", 5)
		&"velas":
			for i in 9:
				var p := Vector3(_rng.randf_range(-0.3, 0.3), 0, _rng.randf_range(-0.3, 0.3))
				var h := _rng.randf_range(0.07, 0.28)
				cyl(p, 0.035, 0.03, h, &"cera", 6)
				cyl(p + Vector3(0, h + 0.01, 0), 0.018, 0.0, 0.06, &"llama", 5)
		&"cadena":
			for i in 22:
				box(Vector3(0, -0.11 * i - 0.06, 0), Vector3(0.09 if i % 2 else 0.025, 0.14, 0.025 if i % 2 else 0.09), &"hierro")
		&"jaula":
			for i in 8:
				var a := TAU * i / 8.0
				cyl(Vector3(cos(a) * 0.42, -2.2, sin(a) * 0.42), 0.025, 0.025, 1.3, &"hierro", 4)
				box(Vector3(cos(a) * 0.21, -0.75, sin(a) * 0.21), Vector3(0.45, 0.04, 0.04), &"hierro", Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -0.75))
			for y: float in [-2.2, -0.9]:
				cyl(Vector3(0, y, 0), 0.45, 0.45, 0.07, &"hierro", 8)
			box(Vector3(0, -0.3, 0), Vector3(0.04, 0.6, 0.04), &"hierro")
		&"estandarte":
			box(Vector3(0, 0, -0.12), Vector3(1.45, 0.06, 0.06), &"hierro")
			for i in 6:
				box(Vector3(-0.48 + i * 0.19, -1.15 - (0.2 if i == 2 or i == 3 else 0.0), -0.12 - (0.03 if i % 2 else 0.0)), Vector3(0.2, 2.2 + (0.4 if i == 2 or i == 3 else 0.0), 0.02), &"tela")
			box(Vector3(0, -1.0, -0.16), Vector3(0.34, 0.34, 0.02), &"bronce", Basis(Vector3.BACK, PI * 0.25))
		&"escombros":
			rubble(Vector3.ZERO, 1.1, 0.8, 22, 0.42)
		&"huesos":
			for i in 16:
				box(Vector3(_rng.randf_range(-0.5, 0.5), 0.04, _rng.randf_range(-0.5, 0.5)), Vector3(0.05, 0.05, _rng.randf_range(0.2, 0.5)), &"hueso", Basis(Vector3.UP, _rng.randf() * TAU))
		&"calaveras":
			for i in 9:
				var p := Vector3(_rng.randf_range(-0.35, 0.35), 0.1 + (0.16 if i > 6 else 0.0), _rng.randf_range(-0.3, 0.3))
				var b := Basis(Vector3.UP, _rng.randf() * TAU)
				cyl(p - Vector3(0, 0.08, 0), 0.08, 0.12, 0.1, &"hueso", 7, false)
				cyl(p + Vector3(0, 0.02, 0), 0.12, 0.05, 0.08, &"hueso", 7)
				box(p + b * Vector3(0, -0.02, -0.11), Vector3(0.13, 0.04, 0.03), DARK, b)
		&"urna":
			cyl(Vector3.ZERO, 0.16, 0.3, 0.4, &"revoque", 9, false)
			cyl(Vector3(0, 0.4, 0), 0.3, 0.12, 0.28, &"revoque", 9, false)
			cyl(Vector3(0, 0.68, 0), 0.12, 0.17, 0.1, &"revoque", 9)
		&"libros":
			for i in 7:
				box(Vector3(_rng.randf_range(-0.2, 0.2), 0.04 + 0.075 * i * 0.6, _rng.randf_range(-0.15, 0.15)), Vector3(0.34, 0.07, 0.26), &"cuero", Basis(Vector3.UP, _rng.randf()))
		&"estante":
			for x: float in [-1.1, 1.1]:
				box(Vector3(x, 1.5, 0), Vector3(0.14, 3.0, 0.55), &"madera_viga")
			box(Vector3(0, 1.5, 0.25), Vector3(2.2, 3.0, 0.05), &"madera_tabla")
			for r in 5:
				var y := 0.15 + r * 0.65
				box(Vector3(0, y, 0), Vector3(2.2, 0.08, 0.55), &"madera_tabla")
				var x := -1.0
				while x < 0.95:
					var w := _rng.randf_range(0.06, 0.13)
					var h := _rng.randf_range(0.3, 0.52)
					if _rng.randf() < 0.82:
						box(Vector3(x + w * 0.5, y + 0.04 + h * 0.5, -0.02), Vector3(w - 0.01, h, 0.36), [&"cuero", &"tela", &"cuero"][_rng.randi() % 3])
					x += w
			solid(Vector3(0, 1.5, 0), Vector3(2.35, 3.0, 0.6))
		&"circulo_piedra":
			cyl(Vector3(0, -0.04, 0), 1.9, 1.85, 0.09, &"losa", 16)
			for i in 20:
				box(Vector3(cos(TAU * i / 20.0) * 1.25, 0.055, sin(TAU * i / 20.0) * 1.25), Vector3(0.3, 0.01, 0.05), &"runa", Basis(Vector3.UP, -TAU * i / 20.0 + PI * 0.5))
			for i in 7:
				var a := TAU * i / 7.0 + 0.2
				var h := _rng.randf_range(0.85, 1.35)
				box(Vector3(cos(a) * 1.65, h * 0.5, sin(a) * 1.65), Vector3(0.4, h, 0.22), STONE, Basis(Vector3.UP, -a + PI * 0.5))
		&"columna_ritual":
			box(Vector3(0, 0.15, 0), Vector3(1.1, 0.3, 1.1))
			cyl(Vector3(0, 0.3, 0), 0.36, 0.24, 2.3, STONE, 4)
			for y: float in [0.8, 1.4, 2.0]:
				box(Vector3(0, y, -0.25), Vector3(0.12, 0.3, 0.03), &"runa")
				box(Vector3(0, y, 0.25), Vector3(0.12, 0.3, 0.03), &"runa")
			cyl(Vector3(0, 2.75, 0), 0.001, 0.15, 0.22, &"runa", 5, false)
			cyl(Vector3(0, 2.97, 0), 0.15, 0.0, 0.34, &"runa", 5)
			solid(Vector3(0, 1.4, 0), Vector3(0.7, 2.8, 0.7))
		&"trono":
			box(Vector3(0, 0.19, 0), Vector3(2.4, 0.38, 1.8))
			box(Vector3(0, 0.7, 0.15), Vector3(1.2, 0.65, 0.9))
			box(Vector3(0, 2.0, 0.65), Vector3(1.4, 2.8, 0.2))
			for x: float in [-0.75, 0.75]:
				box(Vector3(x, 0.85, 0.15), Vector3(0.25, 0.95, 1.0))
				box(Vector3(x, 2.0, 0.66), Vector3(0.24, 3.2, 0.28))
				cyl(Vector3(x, 3.6, 0.66), 0.17, 0.0, 0.6, STONE, 4)
			box(Vector3(0, 2.6, 0.54), Vector3(0.1, 0.9, 0.03), &"runa")
			solid(Vector3(0, 0.6, 0.2), Vector3(1.8, 1.2, 1.4))
		&"portal":
			for x: float in [-1.55, 1.55]:
				box(Vector3(x, 1.8, 0), Vector3(0.55, 3.6, 0.7))
				solid(Vector3(x, 1.8, 0), Vector3(0.6, 3.6, 0.7))
			box(Vector3(0, 3.95, 0), Vector3(3.65, 0.6, 0.75))
			for x: float in [-1.27, 1.27]:
				box(Vector3(x, 1.9, -0.3), Vector3(0.05, 3.4, 0.05), &"runa")
		&"telarana":
			pass
		&"barrera":
			solid(Vector3(0, 1.25, 0), Vector3(4, 2.5, 0.2))
		&"fuego":
			cyl(Vector3(0, -0.02, 0), 0.07, 0.11, 0.1, &"llama", 6, false)
			cyl(Vector3(0, 0.08, 0), 0.11, 0.0, 0.32, &"llama", 6, false)
			cyl(Vector3(0.05, 0.05, 0.03), 0.06, 0.0, 0.22, &"brasa", 5, false)
		&"tarima":
			box(Vector3(0, 0.5, 0), Vector3(1, 1, 1))
			solid(Vector3(0, 0.5, 0), Vector3(1, 1, 1))
		&"gradas":
			for i in 4:
				box(Vector3(0, 0.125 * (i + 1), 0.5 - 0.25 * (i + 0.5)), Vector3(1, 0.25 * (i + 1), 0.26), &"losa")
			var p := PackedVector3Array()
			for x: float in [-0.5, 0.5]:
				p.append_array([Vector3(x, 0, 0.75), Vector3(x, 0, -0.5), Vector3(x, 1, -0.5), Vector3(x, 1, -0.25)])
			_shapes.append([p, false])
		&"grieta":
			# Veta de fractura: cinta quebrada de 3 m sobre el plano XZ, con ramas.
			var pts: Array[Vector3] = [Vector3(-1.5, 0, 0)]
			for i in 9:
				pts.append(Vector3(-1.5 + (i + 1) / 3.0, 0, _rng.randf_range(-0.22, 0.22)))
			for i in 9:
				_vein(pts[i], pts[i + 1], 0.055 * sin(PI * (i + 0.5) / 9.0) + 0.012)
				if i % 3 == 1:
					_vein(pts[i], pts[i] + Vector3(0.35, 0, (0.5 if i % 2 else -0.5)), 0.018)

func _vein(a: Vector3, b: Vector3, w: float) -> void:
	var side := (b - a).cross(Vector3.UP).normalized() * w
	quad(&"runa", a - side, a + side, b + side * 0.7, b - side * 0.7)

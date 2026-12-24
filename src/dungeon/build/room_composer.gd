extends RefCounted
## Utilería para componer una sala en metros (origen = esquina NO de la huella; norte = -Z).

const CELL := 4.0
## Giro (grados) para que el frente (-Z) de una pieza de pared mire hacia adentro.
const INWARD: Array[float] = [180.0, 90.0, 0.0, -90.0]
const WARM := Color(1.0, 0.54, 0.22)
const MAGENTA := Color(1.0, 0.18, 0.7)
const COLD := Color(0.45, 0.6, 1.0)

var id: StringName
var def: Dictionary
var root: RoomTemplate
var w: float
var d: float
var h: float
var rng := RandomNumberGenerator.new()

func _init(template: StringName) -> void:
	id = template
	def = RoomCatalog.ROOMS[id]
	rng.seed = hash(id)
	root = RoomTemplate.new()
	root.name = String(id)
	root.template_id = id
	root.size = def.size
	root.height = def.h
	w = def.size.x * CELL
	d = def.size.y * CELL
	h = def.h
	for i in (def.sockets as Array).size():
		var s: Array = def.sockets[i]
		var sock := DoorSocket.new()
		sock.index = i
		sock.cell = Vector2i(s[0], s[1])
		sock.dir = s[2]
		sock.level = s[3]
		sock.position = _edge(sock.cell, sock.dir, 0.0) + Vector3(0, int(s[3]) * 2.0, 0)
		add(sock, "boca_%d" % i)

func add(n: Node, label: String) -> Node:
	n.name = label
	root.add_child(n, true)
	n.owner = root
	return n

func prop(piece: StringName, x: float, z: float, yaw: float = 0.0, y: float = 0.0, scale: Vector3 = Vector3.ONE,
		socket: int = -1, closed: bool = false) -> KitPiece:
	var p := KitPiece.new()
	p.piece = piece
	p.socket = socket
	p.closed = closed
	p.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)) * Basis.from_scale(scale), Vector3(x, y, z))
	add(p, String(piece))
	return p

func _edge(cell: Vector2i, dir: int, inset: float) -> Vector3:
	var c := Vector3((cell.x + 0.5) * CELL, 0, (cell.y + 0.5) * CELL)
	var out: Vector2i = DungeonGenerator.DIRS[dir]
	return c + Vector3(out.x, 0, out.y) * (CELL * 0.5 - inset)

func _column(cell: Vector2i, dir: int, y0: float, y1: float, socket: int = -1, closed: bool = false, plain: bool = false) -> void:
	var at := _edge(cell, dir, 0.3)
	var y := y0
	while y1 - y > 0.01:
		var seg := minf(5.0, y1 - y)
		var piece: StringName = &"muro"
		if not plain and seg > 4.9 and socket < 0:
			var r := rng.randf()
			piece = &"muro_arco_ciego" if r < 0.3 else (&"muro_danado" if r < 0.42 else &"muro")
		prop(piece, at.x, at.z, INWARD[dir], y, Vector3(1, seg / 5.0, 1), socket, closed)
		y += seg

## Perímetro completo. Cada boca lleva su variante con puerta y su variante tapiada.
func walls(plain: bool = false, skip: Array = []) -> void:
	var size: Vector2i = def.size
	var corridor: bool = def.role == &"pasillo"
	for x in size.x:
		for z in size.y:
			for dir in 4:
				var cell := Vector2i(x, z)
				var n: Vector2i = cell + DungeonGenerator.DIRS[dir]
				if n.x >= 0 and n.y >= 0 and n.x < size.x and n.y < size.y or skip.has(dir):
					continue
				var socket := -1
				for i in (def.sockets as Array).size():
					var s: Array = def.sockets[i]
					if s[0] == x and s[1] == z and s[2] == dir:
						socket = i
				if socket < 0:
					_column(cell, dir, 0.0, h, -1, false, plain)
					continue
				var y := int(def.sockets[socket][3]) * 2.0
				_column(cell, dir, 0.0, h, socket, true, true)
				if corridor:
					continue
				if y > 0.0:
					_column(cell, dir, 0.0, y, socket, false)
				var door := minf(5.0, h - y)
				var at := _edge(cell, dir, 0.3)
				prop(&"muro_puerta", at.x, at.z, INWARD[dir], y, Vector3(1, door / 5.0, 1), socket, false)
				_column(cell, dir, y + door, h, socket, false)

func corners(height: float = -1.0) -> void:
	for x: float in [0.45, w - 0.45]:
		for z: float in [0.45, d - 0.45]:
			prop(&"esquina", x, z, 0, 0, Vector3(1, (h if height < 0 else height) / 5.0, 1))

func floors(skip: Array = [], mix: float = 0.12) -> void:
	for x in (def.size as Vector2i).x:
		for z in (def.size as Vector2i).y:
			if skip.has(Vector2i(x, z)):
				continue
			var r := rng.randf()
			var piece: StringName = &"piso_roto" if r < mix else (&"piso_b" if r < mix + 0.28 else &"piso_a")
			prop(piece, (x + 0.5) * CELL, (z + 0.5) * CELL, 90.0 * (rng.randi() % 4))

## Bóvedas de crucería por tramos (anchos en metros). Pilares en los arranques interiores y pilastras en los muros.
func vaults(xs: Array, zs: Array, sy: float = 1.0, pillars: bool = true, pilasters: bool = true) -> void:
	var y := h - 5.0 * sy
	var spring := y + 3.2 * sy
	var xe: Array[float] = [0.0]
	for v: float in xs:
		xe.append(xe.back() + v)
	var ze: Array[float] = [0.0]
	for v: float in zs:
		ze.append(ze.back() + v)
	for i in xs.size():
		for j in zs.size():
			prop(&"techo_boveda", xe[i] + float(xs[i]) * 0.5, ze[j] + float(zs[j]) * 0.5, 0, y,
				Vector3(float(xs[i]) / 4.0, sy, float(zs[j]) / 4.0))
	for i in xe.size():
		for j in ze.size():
			var edge_x := i == 0 or i == xe.size() - 1
			var edge_z := j == 0 or j == ze.size() - 1
			if not edge_x and not edge_z and pillars:
				prop(&"pilar", xe[i], ze[j], 0, 0, Vector3(1, spring / 5.0, 1))
			elif edge_x != edge_z and pilasters:
				var px := clampf(xe[i], 0.72, w - 0.72)
				var pz := clampf(ze[j], 0.72, d - 0.72)
				if not _door_near(px, pz):
					prop(&"pilar", px, pz, 0, 0, Vector3(0.6, spring / 5.0, 0.6))

func _door_near(x: float, z: float) -> bool:
	for s: Array in def.sockets:
		var p := _edge(Vector2i(s[0], s[1]), s[2], 0.5)
		if Vector2(p.x - x, p.z - z).length() < 2.3:
			return true
	return false

func light(pos: Vector3, color: Color, energy: float, radius: float, shadow: bool = false, flicker: float = 0.0) -> DynamicLight:
	var l := DynamicLight.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.omni_attenuation = 1.2
	l.parpadeo = flicker
	l.puede_sombra = shadow
	add(l, "luz")
	return l

## Antorcha en la pared del borde (cell, dir); along desplaza sobre el muro.
func torch(cx: int, cz: int, dir: int, along: float = 0.0, y: float = 2.5, lit: bool = true) -> void:
	var out: Vector2i = DungeonGenerator.DIRS[dir]
	var at := _edge(Vector2i(cx, cz), dir, 0.64) + Vector3(-out.y, 0, out.x) * along + Vector3(0, y, 0)
	prop(&"antorcha", at.x, at.z, INWARD[dir], y)
	if lit:
		var tip := at + Vector3(-out.x, 0, -out.y) * 0.32 + Vector3(0, 0.42, 0)
		_flame(tip, 0.55)
		light(tip + Vector3(-out.x, 0.1, -out.y) * 0.25, WARM, 2.6, 9.5, true, 0.16)

func brazier(x: float, z: float, y: float = 0.0, shadow: bool = true) -> void:
	prop(&"brasero", x, z, rng.randf() * 360.0, y)
	_flame(Vector3(x, y + 0.98, z), 1.15)
	light(Vector3(x, y + 1.7, z), WARM, 3.2, 11.0, shadow, 0.14)

func _flame(at: Vector3, size: float) -> void:
	var f := FlameFx.new()
	f.size = size
	f.position = at
	add(f, "llama")

func candles(x: float, z: float, y: float = 0.0, lit: bool = false) -> void:
	prop(&"velas", x, z, rng.randf() * 360.0, y)
	if lit:
		light(Vector3(x, y + 0.6, z), WARM, 0.8, 4.0, false, 0.1)

## Haz de luz desde arriba (se ve en la niebla volumétrica).
func shaft(x: float, z: float, color: Color, energy: float = 6.0, angle: float = 24.0, y: float = -1.0) -> void:
	var l := SpotLight3D.new()
	l.position = Vector3(x, (h - 0.6) if y < 0 else y, z)
	l.rotation_degrees = Vector3(-90, 0, 0)
	l.light_color = color
	l.light_energy = energy
	l.spot_range = l.position.y + 2.0
	l.spot_angle = angle
	l.spot_angle_attenuation = 1.4
	l.light_volumetric_fog_energy = 7.0
	l.distance_fade_enabled = true
	l.distance_fade_begin = 40.0
	add(l, "haz")
	_dust(l.position, angle)

## Motas lentas dentro del haz.
func _dust(top: Vector3, angle: float) -> void:
	var p := CPUParticles3D.new()
	var reach := top.y * tan(deg_to_rad(angle)) * 0.6
	p.amount = 40
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.position = Vector3(top.x, top.y * 0.45, top.z)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(reach, top.y * 0.45, reach)
	p.direction = Vector3.DOWN
	p.spread = 40.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.02
	p.initial_velocity_max = 0.09
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.3
	p.visibility_range_end = 40.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.75, 0.8, 1.0, 0.35)
	var q := QuadMesh.new()
	q.size = Vector2(0.018, 0.018)
	q.material = m
	p.mesh = q
	add(p, "polvo")

## Veta de fractura en el piso, de a hacia b.
func vein(a: Vector2, b: Vector2, y: float = 0.015, glow: bool = true) -> void:
	var dir := b - a
	var p := prop(&"grieta", (a.x + b.x) * 0.5, (a.y + b.y) * 0.5, rad_to_deg(-dir.angle()), y,
		Vector3(dir.length() / 3.0, 1, 1.4))
	p.name = "veta"
	if glow:
		light(Vector3(p.position.x, y + 0.35, p.position.z), MAGENTA, 0.9, 4.5)

## Veta trepando un muro.
func wall_vein(cx: int, cz: int, dir: int, along: float, y: float, len: float = 3.0, tilt: float = 70.0) -> void:
	var out: Vector2i = DungeonGenerator.DIRS[dir]
	var at := _edge(Vector2i(cx, cz), dir, 0.68) + Vector3(-out.y, 0, out.x) * along + Vector3(0, y, 0)
	var p := prop(&"grieta", at.x, at.z, 0, y)
	p.basis = Basis(Vector3.UP, deg_to_rad(INWARD[dir])) * Basis(Vector3.BACK, deg_to_rad(tilt)) \
		* Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(len / 3.0, 1, 1))
	light(at + Vector3(-out.x, 0, -out.y) * 0.45, MAGENTA, 1.1, 5.0)

## Tarima con piso arriba y sillares en el canto.
func dais(x: float, z: float, sx: float, sz: float, height: float) -> void:
	var nx := ceili(sx / 4.0)
	var nz := ceili(sz / 4.0)
	for i in nx:
		for j in nz:
			prop(&"piso_a", x + sx * (i + 0.5) / nx, z + sz * (j + 0.5) / nz, 0, height,
				Vector3(sx / nx / 4.0, 1, sz / nz / 4.0))
	var mx := ceili(sx / 2.0)
	var mz := ceili(sz / 2.0)
	for i in mx:
		for k: float in [0.2, sz - 0.2]:
			prop(&"tarima", x + sx * (i + 0.5) / mx, z + k, 0, 0, Vector3(sx / mx - 0.02, height - 0.02, 0.4))
	for i in mz:
		for k: float in [0.2, sx - 0.2]:
			prop(&"tarima", x + k, z + sz * (i + 0.5) / mz, 0, 0, Vector3(0.4, height - 0.02, sz / mz - 0.02))

## Escalones bajos. (x,z) = borde alto; yaw = hacia dónde baja (0 = +Z, 90 = +X).
func steps(x: float, z: float, width: float, height: float, yaw: float = 0.0, run: float = 1.4) -> void:
	var dir := Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(yaw))
	prop(&"gradas", x + dir.x * run * 0.5, z + dir.z * run * 0.5, yaw, 0, Vector3(width, height, run))

func mark(role: StringName, x: float, z: float, y: float = 0.0, yaw: float = 0.0) -> Marker3D:
	var m := Marker3D.new()
	m.position = Vector3(x, y, z)
	m.rotation_degrees.y = yaw
	m.set_meta(&"role", role)
	add(m, String(role))
	return m

func marks(role: StringName, points: Array, y: float = 0.0) -> void:
	for p: Vector2 in points:
		mark(role, p.x, p.y, y)

func web(x: float, z: float, y: float, yaw: float) -> void:
	prop(&"telarana", x, z, yaw, y)

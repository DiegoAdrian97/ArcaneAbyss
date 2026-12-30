class_name Huellas
extends Node3D
## Rastros del jugador, enemigos, vecinos y monturas: calcos en un MultiMesh con tope y una textura chica
## que aplasta el pasto. Se borran solos (más rápido con lluvia o nieve). Trabaja a 10 Hz, nada por cuadro.

const MAX := 320
const REACH := 26.0
const TICK := 0.1
const LIFE := 45.0
const CELLS := 64 ## texels del rastro de pasto
const SPAN := 32.0 ## metros que cubre antes de repetirse

var atmosfera: Atmosphere
var clock := 0.0 ## corre más rápido cuando el agua o la nieve borran
var _mm: MultiMesh
var _mat: ShaderMaterial
var _next := 0
var _last: Dictionary[int, Vector3] = {}
var _foot: Dictionary[int, bool] = {}
var _wait := 0.0
var _trail: Image
var _trail_tex: ImageTexture
var _grass: ShaderMaterial
var _fade := 0.0
var _dirty := false
var _node: MultiMeshInstance3D
var _spots := PackedVector3Array()
var _born := PackedFloat32Array()
var _box_wait := 0.0


## Color de la huella según el piso; alfa 0 = ahí no queda marca.
static func mark(surface: StringName, wet: float, snowy: bool, ash: float) -> Color:
	if surface == &"nieve" or (snowy and surface == &"tierra"):
		return Color(0.24, 0.3, 0.42, 0.55)
	if surface != &"tierra":
		return Color(0, 0, 0, 0)
	if wet > 0.45:
		return Color(0.05, 0.035, 0.02, 0.65) # barro
	if ash > 0.03:
		return Color(0.06, 0.05, 0.045, 0.55) # ceniza
	return Color(0.09, 0.06, 0.035, 0.4) # tierra y arena


func _ready() -> void:
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	_mat = MaterialLibrary.shader_material("huella")
	_mat.set_shader_parameter(&"vida", LIFE)
	quad.material = _mat
	_mm.mesh = quad
	_mm.instance_count = MAX
	_mm.visible_instance_count = 0
	_spots.resize(MAX)
	_born.resize(MAX)
	_born.fill(-LIFE)
	_node = MultiMeshInstance3D.new()
	var node := _node
	node.visible = false
	node.multimesh = _mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.top_level = true
	add_child(node)
	_trail = Image.create_empty(CELLS, CELLS, false, Image.FORMAT_L8)
	_trail_tex = ImageTexture.create_from_image(_trail)
	_grass = MaterialLibrary.get_material(&"pasto") as ShaderMaterial
	if _grass:
		_grass.set_shader_parameter(&"rastro", _trail_tex)


func count() -> int:
	return _mm.visible_instance_count


## Deja una marca. `dir` = hacia dónde iba; `hoof` = animal.
func stamp(at: Vector3, normal: Vector3, dir: Vector3, color: Color, hoof: bool, size: float) -> void:
	if color.a <= 0.0:
		return
	var fwd := dir.slide(normal).normalized()
	if fwd == Vector3.ZERO:
		return
	var right := fwd.cross(normal).normalized()
	var width := size * (1.0 if hoof else 0.55)
	_mm.set_instance_transform(_next, Transform3D(Basis(right * width, normal, -fwd * size), at + normal * 0.025))
	_mm.set_instance_color(_next, color)
	_mm.set_instance_custom_data(_next, Color(clock, 1.0 if hoof else 0.0, 0.0, 0.0))
	_spots[_next] = at
	_born[_next] = clock
	_node.visible = true
	_node.custom_aabb = _node.custom_aabb.merge(AABB(at, Vector3.ZERO).grow(1.0)) if _node.custom_aabb.has_volume() else AABB(at, Vector3.ZERO).grow(1.0)
	_next = (_next + 1) % MAX
	_mm.visible_instance_count = maxi(_mm.visible_instance_count, _next if _next else MAX)


## Aplasta el pasto alrededor de `at`.
func trample(at: Vector3) -> void:
	var cx := floori(at.x / SPAN * CELLS)
	var cz := floori(at.z / SPAN * CELLS)
	for dz in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var x := posmod(cx + dx, CELLS)
			var z := posmod(cz + dz, CELLS)
			var push := 1.0 if dx == 0 and dz == 0 else 0.55
			if _trail.get_pixel(x, z).r < push:
				_trail.set_pixel(x, z, Color(push, push, push))
				_dirty = true


## El pasto se va levantando.
func fade_trail(amount: float) -> void:
	var bytes := _trail.get_data()
	var step := maxi(int(amount * 255.0), 1)
	for i in bytes.size():
		if bytes[i] > 0:
			bytes[i] = maxi(bytes[i] - step, 0)
			_dirty = true
	_trail.set_data(CELLS, CELLS, false, Image.FORMAT_L8, bytes)


func trail_at(at: Vector3) -> float:
	return _trail.get_pixel(posmod(floori(at.x / SPAN * CELLS), CELLS), posmod(floori(at.z / SPAN * CELLS), CELLS)).r


## Caja de las huellas que todavía se ven: sin esto el lote entero se dibujaba mirando para cualquier lado.
func fit() -> void:
	var box := AABB()
	var any := false
	for i in _mm.visible_instance_count:
		if clock - _born[i] > LIFE:
			continue
		box = box.expand(_spots[i]) if any else AABB(_spots[i], Vector3.ZERO)
		any = true
	_node.visible = any
	if any:
		_node.custom_aabb = box.grow(1.0)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or atmosfera == null:
		return
	_wait = TICK
	var weather := atmosfera.clima
	var erasing := weather in [&"lluvia", &"tormenta", &"nieve", &"ventisca"]
	clock += TICK * (6.0 if erasing else 1.0)
	_mat.set_shader_parameter(&"ahora", clock)
	_box_wait -= TICK
	if _box_wait <= 0.0:
		_box_wait = 1.0
		fit()
	_fade += TICK * (6.0 if erasing else 1.0)
	if _fade >= 2.0:
		_fade = 0.0
		fade_trail(0.1) # unos 20 s en volver a pararse
	var player := GameSession.player as Player
	if is_instance_valid(player) and player.is_inside_tree() and not atmosfera.region.interior:
		var mounted := player.riding != null and player.riding.active()
		_track(player, player.global_position, mounted)
		for group: StringName in [&"enemies", &"npcs"]:
			for n: Node in get_tree().get_nodes_in_group(group):
				var a := n as Node3D
				if a and a.visible and a.global_position.distance_squared_to(player.global_position) < REACH * REACH:
					var enemy := a as Enemy
					_track(a, a.global_position, enemy != null and String(enemy.def.id).begins_with("fiera"))
	if _last.size() > 120:
		_last.clear()
		_foot.clear()
	if _dirty:
		_dirty = false
		_trail_tex.update(_trail)


func _track(who: Node3D, at: Vector3, hoof: bool) -> void:
	var id := who.get_instance_id()
	var before: Vector3 = _last.get(id, at)
	if not _last.has(id):
		_last[id] = at
		return
	var moved := at - before
	moved.y = 0.0
	if moved.length() < (1.1 if hoof else 0.75):
		return
	_last[id] = at
	var region := World.current.level_root as Region if is_instance_valid(World.current) else null
	if moved.length() > 6.0 or region == null or not region.contains(at.x, at.z):
		return
	var ground := region.height_at(at.x, at.z)
	if absf(at.y - ground) > 0.35: # sobre un puente, un techo o en el aire
		return
	trample(at)
	_foot[id] = not _foot.get(id, false)
	var side := moved.cross(Vector3.UP).normalized() * (0.17 if _foot[id] else -0.17) * (1.8 if hoof else 1.0)
	var spot := at + side
	spot.y = region.height_at(spot.x, spot.z)
	var phase := Estacion.fase(GameSession.world.day, GameSession.world.hour)
	var color := mark(region.surface_at(spot.x, spot.z), atmosfera.wetness(),
		Estacion.peso(phase, 3) > 0.5 or atmosfera.region.nieve > 0.3, atmosfera.region.ceniza)
	stamp(spot, region.normal_at(spot.x, spot.z), moved, color, hoof, 0.24 if hoof else 0.34)

class_name SombraContacto
extends Node3D
## Mancha suave bajo personajes y objetos, en todas las calidades. Una sola textura y un tope de calcomanías.

const MAX := 56
const REACH := 28.0
const GROUP := &"apoyados" ## nodos con meta "apoyados": PackedVector4Array (x, y, z, radio) en el mundo

var _pool: Array[Decal] = []
var _actors: Array[Node3D] = []
var _props: Array[Vector4] = []
var _wait := 0.0
static var _tex: GradientTexture2D


static func texture() -> GradientTexture2D:
	if _tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0, 0.62), Color(0, 0, 0, 0.4), Color(0, 0, 0, 0)])
		_tex = GradientTexture2D.new()
		_tex.gradient = g
		_tex.fill = GradientTexture2D.FILL_RADIAL
		_tex.fill_from = Vector2(0.5, 0.5)
		_tex.fill_to = Vector2(0.5, 0.0)
		_tex.width = 64
		_tex.height = 64
	return _tex


## Los `n` puntos (x, y, z, radio) más cercanos a `here` dentro de `reach`.
static func nearest(points: Array[Vector4], here: Vector3, reach: float, n: int) -> Array[Vector4]:
	var out: Array[Vector4] = []
	for p in points:
		if here.distance_squared_to(Vector3(p.x, p.y, p.z)) < reach * reach:
			out.append(p)
	out.sort_custom(func(a: Vector4, b: Vector4) -> bool:
		return here.distance_squared_to(Vector3(a.x, a.y, a.z)) < here.distance_squared_to(Vector3(b.x, b.y, b.z)))
	return out.slice(0, n)


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = 0.6
		_collect(cam.global_position)
	var used := 0
	for a in _actors:
		if is_instance_valid(a) and a.visible and used < MAX:
			_put(used, a.global_position, 0.55)
			used += 1
	for p in _props:
		if used >= MAX:
			break
		_put(used, Vector3(p.x, p.y, p.z), p.w)
		used += 1
	for i in range(used, _pool.size()):
		_pool[i].visible = false


func _collect(here: Vector3) -> void:
	_actors.clear()
	for group: StringName in [&"enemies", &"npcs"]:
		for n: Node in get_tree().get_nodes_in_group(group):
			var a := n as Node3D
			if a and a.global_position.distance_squared_to(here) < REACH * REACH and _actors.size() < 24:
				_actors.append(a)
	var all: Array[Vector4] = []
	for holder: Node in get_tree().get_nodes_in_group(GROUP):
		for p: Vector4 in holder.get_meta(&"apoyados", PackedVector4Array()):
			all.append(p)
	_props = nearest(all, here, REACH, MAX - _actors.size())


func _put(i: int, at: Vector3, radius: float) -> void:
	if i == _pool.size():
		var d := Decal.new()
		d.texture_albedo = texture()
		d.upper_fade = 2.0
		d.lower_fade = 2.0
		d.normal_fade = 0.4
		d.distance_fade_enabled = true
		d.distance_fade_begin = REACH * 0.7
		d.distance_fade_length = REACH * 0.3
		d.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(d)
		_pool.append(d)
	var decal := _pool[i]
	decal.visible = true
	decal.size = Vector3(radius * 2.0, 0.5, radius * 2.0)
	decal.global_position = at + Vector3.UP * 0.05

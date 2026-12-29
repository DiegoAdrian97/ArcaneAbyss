class_name FaunaChica
extends Node3D
## Bichos chicos cerca del jugador: liebres, ardillas y sapos que huyen; cuervos en bandada, patos en el
## agua y murciélagos de noche. Mallas simples, un MultiMesh por especie y tope fijo.

enum Kind { LIEBRE, ARDILLA, SAPO, CUERVO, PATO, MURCIELAGO }

const COUNT: Array[int] = [4, 4, 6, 9, 5, 10]
const SCARE: Array[float] = [10.0, 8.0, 3.5, 13.0, 8.0, 0.0]
const SPEED: Array[float] = [8.0, 4.5, 2.2, 7.0, 3.0, 6.0]
const FAR := 70.0

var data: TerrainData
var _groups: Dictionary[int, Dictionary] = {} ## Kind -> {node, animals}
var _water := PackedVector3Array()
var _rng := RandomNumberGenerator.new()
var _tick := 0.0
var _time := 0.0

static var _meshes: Dictionary[int, ArrayMesh] = {}
static var _mat: StandardMaterial3D


## Hacia dónde escapa: lejos del jugador, con un quiebre. ZERO = tranquilo.
static func flee(at: Vector2, player: Vector2, radius: float, zig: float) -> Vector2:
	if radius <= 0.0 or at.distance_to(player) >= radius:
		return Vector2.ZERO
	return (at - player).normalized().rotated(zig)


## ¿Sale a esta hora, con este clima y en esta estación?
static func out_now(kind: Kind, hour: float, weather: StringName, season: int) -> bool:
	var night := hour >= 20.5 or hour < 5.5
	var rain := weather in [&"lluvia", &"tormenta", &"ventisca"]
	match kind:
		Kind.MURCIELAGO:
			return night and not rain and season != 3
		Kind.SAPO:
			return season != 3 and (night or rain)
		Kind.PATO:
			return not night and season != 3
		Kind.LIEBRE:
			return not rain
		_:
			return not night and not rain


func _ready() -> void:
	_rng.randomize()
	var rumor := get_parent().get_parent().get_node_or_null(^"Agua/Rumor") as RiverVoice
	if rumor:
		_water = rumor.points


func _process(delta: float) -> void:
	var p := GameSession.player as Node3D
	if data == null or not is_instance_valid(p) or not p.is_inside_tree():
		return
	var here := to_local(p.global_position)
	var at := Vector2(here.x, here.z)
	_time += delta
	_tick -= delta
	if _tick <= 0.0:
		_tick = 1.0
		_census(at)
	for kind: int in _groups:
		_move(kind, at, delta)


func _census(at: Vector2) -> void:
	var half := (data.size - 1) * 0.5
	var inside := maxf(absf(at.x), absf(at.y)) < half
	var w := GameSession.world
	for kind: int in COUNT.size():
		var wanted := inside and out_now(kind, w.hour, w.weather, Estacion.de(w.day))
		if _groups.has(kind):
			var g := _groups[kind]
			if not wanted or (g.home as Vector2).distance_to(at) > FAR:
				(g.node as Node).queue_free()
				_groups.erase(kind)
		elif wanted:
			var home := _home(kind, at)
			if home != Vector2.INF:
				_groups[kind] = _spawn(kind, home)
				return # de a un grupo por segundo


func _home(kind: int, at: Vector2) -> Vector2:
	if kind == Kind.PATO or kind == Kind.SAPO:
		for q in _water:
			var d := Vector2(q.x, q.z).distance_to(at)
			if d > 14.0 and d < 55.0 and _rng.randf() < 0.3:
				return Vector2(q.x, q.z)
		if kind == Kind.PATO:
			return Vector2.INF
	var half := (data.size - 1) * 0.5 - 4.0
	var q := at + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(12.0 if kind == Kind.MURCIELAGO else 20.0, 40.0)
	if absf(q.x) > half or absf(q.y) > half or data.normal_at(q.x, q.y).y < 0.85:
		return Vector2.INF
	if not data.surface.is_empty() and data.surface[data.index_at(q.x, q.y)] != 0:
		return Vector2.INF
	return q


func _spawn(kind: int, home: Vector2) -> Dictionary:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var flyer := kind == Kind.CUERVO or kind == Kind.MURCIELAGO
	if flyer:
		mm.use_colors = true
		mm.use_custom_data = true
	mm.mesh = Fauna._wings() if flyer else _mesh(kind)
	mm.instance_count = COUNT[kind]
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(home.x - 60.0, -40.0, home.y - 60.0), Vector3(120, 200, 120))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.visibility_range_end = 0.0
	if flyer:
		node.material_override = MaterialLibrary.shader_material("ave")
	add_child(node)
	var animals: Array[Dictionary] = []
	for i in COUNT[kind]:
		var q := home + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.3, 6.0)
		animals.append({"at": q, "yaw": _rng.randf() * TAU, "run": 0.0, "up": 0.0, "phase": _rng.randf() * TAU})
		if flyer:
			mm.set_instance_color(i, Color(0.03, 0.03, 0.05) if kind == Kind.CUERVO else Color(0.07, 0.05, 0.06))
	return {"node": node, "home": home, "animals": animals}


func _level(q: Vector2) -> float:
	var y := data.height_at(q.x, q.y)
	for w in _water:
		if Vector2(w.x, w.z).distance_squared_to(q) < 36.0:
			y = maxf(y, w.y)
	return y


func _move(kind: int, player: Vector2, delta: float) -> void:
	var g := _groups[kind]
	var mm := (g.node as MultiMeshInstance3D).multimesh
	var i := 0
	for a: Dictionary in g.animals:
		var at: Vector2 = a.at
		var away := flee(at, player, SCARE[kind], sin(_time * 3.0 + float(a.phase)) * 0.8)
		if away != Vector2.ZERO:
			if a.run <= 0.0 and i == 0 and kind == Kind.CUERVO:
				AudioService.play(&"paisaje_cuervo", to_global(Vector3(at.x, _level(at) + 1.0, at.y)), 0.1)
			a.run = 2.5
			a.yaw = atan2(-away.x, -away.y)
		a.run = maxf(float(a.run) - delta, 0.0)
		var running: bool = a.run > 0.0
		var y := 0.0
		var size := 1.0
		var pitch := 0.0
		if kind == Kind.MURCIELAGO:
			var t := _time * 1.7 + float(a.phase)
			at = (g.home as Vector2) + Vector2(cos(t) * (4.0 + i * 0.6), sin(t * 1.4) * (3.0 + i * 0.4))
			a.yaw = -t
			y = data.height_at(at.x, at.y) + 3.5 + sin(t * 3.1) * 1.2
			size = 0.55
		else:
			var speed := SPEED[kind] if running else 0.0
			if kind == Kind.PATO and not running:
				speed = 0.25
				a.yaw += sin(_time * 0.4 + float(a.phase)) * delta
				if at.distance_to(g.home) > 4.0:
					var back: Vector2 = (g.home as Vector2) - at
					a.yaw = atan2(-back.x, -back.y)
			at += Vector2(-sin(a.yaw), -cos(a.yaw)) * speed * delta
			y = _level(at)
			match kind:
				Kind.LIEBRE:
					y += absf(sin(_time * 11.0 + float(a.phase))) * 0.35 if running else 0.0
					pitch = sin(_time * 11.0 + float(a.phase)) * 0.3 if running else 0.0
				Kind.SAPO:
					# Saltitos sueltos aunque nadie moleste.
					var hop := maxf(sin(_time * 1.3 + float(a.phase) * 4.0) - 0.9, 0.0) * 3.0
					y += absf(sin(_time * 9.0)) * 0.25 if running else hop
				Kind.CUERVO:
					a.up = move_toward(float(a.up), 9.0 if running else 0.0, delta * (4.0 if running else 1.5))
					y += float(a.up)
					if not running and a.up <= 0.01:
						y += maxf(sin(_time * 6.0 + float(a.phase)), 0.0) * 0.05 + 0.08
					size = 0.75
				Kind.PATO:
					a.up = move_toward(float(a.up), 3.0 if running and at.distance_to(player) < 4.0 else 0.0, delta * 2.0)
					y += float(a.up) + sin(_time * 2.0 + float(a.phase)) * 0.015
				Kind.ARDILLA:
					y += absf(sin(_time * 14.0)) * 0.08 if running else 0.0
		a.at = at
		var frame := Transform3D(Basis.from_euler(Vector3(pitch, a.yaw, 0)).scaled(Vector3.ONE * size), Vector3(at.x, y, at.y))
		mm.set_instance_transform(i, frame)
		if mm.use_custom_data:
			var flying: bool = kind == Kind.MURCIELAGO or float(a.up) > 0.1
			mm.set_instance_custom_data(i, Color(i * 0.17, 1.2 if flying else 0.0, 0.0 if flying else 1.0, 0.6 if kind == Kind.MURCIELAGO else 0.22))
		i += 1


## Cuerpo, cabeza y detalles con bolas achatadas y color por vértice.
static func _mesh(kind: int) -> ArrayMesh:
	if _meshes.has(kind):
		return _meshes[kind]
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.roughness = 0.95
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blob := func(at: Vector3, r: Vector3, color: Color) -> void:
		var ball := SphereMesh.new()
		ball.radius = 1.0
		ball.height = 2.0
		ball.radial_segments = 8
		ball.rings = 4
		var arrays := ball.get_mesh_arrays()
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i: int in arrays[Mesh.ARRAY_INDEX]:
			st.set_color(color)
			st.set_normal((normals[i] / r).normalized())
			st.add_vertex(at + verts[i] * r)
	var fur := Color("8a6a48")
	match kind:
		Kind.LIEBRE:
			blob.call(Vector3(0, 0.17, 0.02), Vector3(0.11, 0.13, 0.19), fur)
			blob.call(Vector3(0, 0.3, -0.17), Vector3(0.08, 0.08, 0.09), fur)
			blob.call(Vector3(-0.035, 0.45, -0.15), Vector3(0.022, 0.12, 0.035), fur.darkened(0.2))
			blob.call(Vector3(0.035, 0.45, -0.15), Vector3(0.022, 0.12, 0.035), fur.darkened(0.2))
			blob.call(Vector3(0, 0.2, 0.22), Vector3(0.06, 0.06, 0.05), Color("e8e0d0"))
		Kind.ARDILLA:
			var red := Color("9a4a22")
			blob.call(Vector3(0, 0.09, 0.0), Vector3(0.06, 0.07, 0.11), red)
			blob.call(Vector3(0, 0.17, -0.1), Vector3(0.048, 0.048, 0.055), red)
			blob.call(Vector3(0, 0.2, 0.14), Vector3(0.045, 0.14, 0.07), red.lightened(0.15))
		Kind.SAPO:
			var green := Color("46622c")
			blob.call(Vector3(0, 0.05, 0.0), Vector3(0.09, 0.055, 0.11), green)
			blob.call(Vector3(-0.045, 0.1, -0.07), Vector3.ONE * 0.026, Color("c8b040"))
			blob.call(Vector3(0.045, 0.1, -0.07), Vector3.ONE * 0.026, Color("c8b040"))
			blob.call(Vector3(-0.09, 0.025, 0.06), Vector3(0.04, 0.025, 0.07), green.darkened(0.2))
			blob.call(Vector3(0.09, 0.025, 0.06), Vector3(0.04, 0.025, 0.07), green.darkened(0.2))
		_:
			blob.call(Vector3(0, 0.08, 0.02), Vector3(0.13, 0.11, 0.21), Color("6a5440"))
			blob.call(Vector3(0, 0.25, -0.15), Vector3(0.07, 0.075, 0.08), Color("1f5a3a"))
			blob.call(Vector3(0, 0.17, -0.12), Vector3(0.04, 0.09, 0.045), Color("6a5440"))
			blob.call(Vector3(0, 0.23, -0.25), Vector3(0.035, 0.018, 0.06), Color("d89a20"))
			blob.call(Vector3(0, 0.14, 0.22), Vector3(0.05, 0.035, 0.07), Color("e0d8c8"))
	st.set_material(_mat)
	_meshes[kind] = st.commit()
	return _meshes[kind]

class_name Fauna
extends Node3D
## Los animales que no pelean: manadas pastando que huyen si te acercás, bandadas que levantan vuelo,
## mariposas de día y luciérnagas de noche. Solo existe lo que está cerca del jugador.

const NEAR := 95.0
const FAR := 130.0
const SCARE := 15.0

@export var herds: Array[Dictionary] = [] ## {at: Vector2, kind: ciervo|potro|toro, n, r}
@export var flocks := PackedVector2Array() ## bandadas posadas
@export var meadows := PackedVector3Array() ## x, z, radio: mariposas
@export var damp := PackedVector2Array() ## orillas y claros: luciérnagas

var _data: TerrainData
var _live: Dictionary = {} ## clave -> Dictionary
var _motes: GPUParticles3D
var _butterflies: MultiMeshInstance3D
var _dance: Array[Vector4] = []
var _garden := Vector3.ZERO
var _tick := 0.0
var _rng := RandomNumberGenerator.new()
var _raptors: MultiMeshInstance3D
var _orbit := 0.0
var _sky: MultiMeshInstance3D
var _flight_time := 0.0
var _crossing := 0.0
var _heading := Vector3.FORWARD

static var _bird: ArrayMesh


func _ready() -> void:
	_rng.randomize()
	var terrain := get_parent().get_node_or_null(^"Terrain") as Terrain
	if terrain == null:
		set_process(false)
		return
	_data = terrain.data
	var chica := FaunaChica.new()
	chica.data = _data
	add_child(chica)
	# Aprovechar claros verificados, sin poblar pueblos ni duplicar manadas cercanas.
	herds = herds.duplicate()
	for meadow in meadows:
		var spot := Vector2(meadow.x, meadow.y)
		if meadow.z < 7.5 or _data.normal_at(spot.x, spot.y).y < 0.94:
			continue
		if not _data.surface.is_empty() and _data.surface[_data.index_at(spot.x, spot.y)] != 0:
			continue
		var free_range := true
		for herd in herds:
			if spot.distance_squared_to(herd.at) < 52.0 * 52.0:
				free_range = false
				break
		if free_range:
			herds.append({"at": spot, "kind": [&"ciervo", &"potro", &"toro", &"caballo", &"pantera"][herds.size() % 5], "n": 3, "r": 6.0})


func _process(delta: float) -> void:
	var p := GameSession.player as Node3D
	if not is_instance_valid(p) or not p.is_inside_tree():
		return
	var here := to_local(p.global_position)
	var at := Vector2(here.x, here.z)
	if maxf(absf(at.x), absf(at.y)) > (_data.size - 1) * 0.5 + FAR:
		for key: String in _live:
			(_live[key].node as Node).queue_free()
		_live.clear()
		if _motes:
			_motes.emitting = false
		for swarm: Node3D in [_sky, _raptors, _butterflies]:
			if swarm:
				swarm.visible = false
		return
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		_census(at)
	for key: String in _live:
		var g: Dictionary = _live[key]
		if key[0] == "m":
			_herd(g, at, delta)
		else:
			_flock(g, at, delta)
	_flutter(at, delta)
	if maxf(absf(at.x), absf(at.y)) <= (_data.size - 1) * 0.5:
		_overflight(at, delta)
		_soar(at, delta)
	else:
		if _raptors != null:
			_raptors.visible = false
		if _sky != null:
			_sky.visible = false

# Una pareja planea sobre un claro fijo mientras el jugador atraviesa la zona.
func _soar(at: Vector2, delta: float) -> void:
	_orbit += delta
	if _night() or GameSession.world.weather == &"tormenta":
		if _raptors != null:
			_raptors.visible = false
		return
	if _raptors == null or not _raptors.visible:
		if _tick < 0.49:
			return
		for meadow in meadows:
			var center := Vector2(meadow.x, meadow.y)
			if center.distance_to(at) > 105.0:
				continue
			if _raptors == null:
				_raptors = _swarm(2, 0.0)
				add_child(_raptors)
			_raptors.position = _floor(center) + Vector3.UP * 35.0
			_raptors.visible = true
			break
	if _raptors == null or not _raptors.visible:
		return
	var origin := _raptors.position
	var distance := Vector2(origin.x, origin.z).distance_to(at)
	if distance > 145.0:
		_raptors.visible = false
		return
	for i in 2:
		var phase := _orbit * (0.29 + i * 0.04) + i * PI
		var radial := Vector3(cos(phase), 0.0, sin(phase))
		var pos := radial * (24.0 + i * 7.0)
		pos.y = maxf(_data.height_at(origin.x + pos.x, origin.z + pos.z) + 12.0 - origin.y, 5.0 * i + 2.5 * sin(phase * 0.7))
		var bank := Basis.looking_at(radial.cross(Vector3.UP)) * Basis(Vector3.FORWARD, 0.29)
		var size := 2.1 * (1.0 - smoothstep(110.0, 145.0, distance))
		_raptors.multimesh.set_instance_transform(i, Transform3D(bank.scaled(Vector3.ONE * size), pos))
		_raptors.multimesh.set_instance_color(i, Color("483a32"))
		_raptors.multimesh.set_instance_custom_data(i, Color(0.4 * i, smoothstep(0.65, 0.95, sin(phase * 2.4)), 0.0, 0.14))


func _overflight(at: Vector2, delta: float) -> void:
	_crossing -= delta
	if _crossing <= 0.0 and not _night() and GameSession.world.weather != &"tormenta":
		if _sky == null:
			_sky = _swarm(7, 0.0)
			add_child(_sky)
		_crossing = _rng.randf_range(38.0, 73.0)
		_flight_time = 0.0
		_heading = Vector3.FORWARD.rotated(Vector3.UP, _rng.randf_range(-PI, PI))
		_sky.position = _floor(at) - _heading * 84.0 + Vector3.UP * 29.0
		_sky.rotation.y = atan2(-_heading.x, -_heading.z)
		_sky.visible = true
		for i in 7:
			_sky.multimesh.set_instance_color(i, Color("393b43").lightened(0.025 * i))
	if _sky == null or not _sky.visible:
		return
	_flight_time += delta
	if _flight_time >= 24.0:
		_sky.visible = false
		return
	_sky.position += _heading * delta * 7.0
	var floor_y := _data.height_at(_sky.position.x, _sky.position.z)
	_sky.position.y = maxf(floor_y + 15.0, move_toward(_sky.position.y, floor_y + 29.0, delta * 2.5))
	var fade := smoothstep(0.0, 2.0, minf(_flight_time, 24.0 - _flight_time))
	for i in 7:
		var rank := float((i + 1) / 2)
		var phase := _flight_time * 1.15 - rank * 0.62 + i * 0.14
		var offset := Vector3(rank * (2.2 if i % 2 else -2.2), 0.48 * sin(phase), rank * 1.65 + 0.28 * cos(phase))
		var wings := smoothstep(-0.42, 0.18, sin(phase))
		var bank := Basis(Vector3.FORWARD, 0.13 * cos(phase)).scaled(Vector3.ONE * (1.35 * fade))
		_sky.multimesh.set_instance_transform(i, Transform3D(bank, offset))
		_sky.multimesh.set_instance_custom_data(i, Color(i * 0.13, wings, 0.0, 0.19))


func _night() -> bool:
	return GameSession.world.hour >= 20.5 or GameSession.world.hour < 5.5


func _census(at: Vector2) -> void:
	for key: String in _live.keys():
		if (_live[key].home as Vector2).distance_to(at) > FAR:
			(_live[key].node as Node).queue_free()
			_live.erase(key)
	var active := 0
	for key: String in _live:
		if key.begins_with("m"):
			active += (_live[key].animals as Array).size()
	for i in herds.size():
		if active >= 12:
			break
		var key := "m%d" % i
		if not _live.has(key) and _inside(herds[i].at, at):
			var paths: Array[String] = [Mounts.SCENE % herds[i].kind]
			if herds[i].kind == &"ciervo":
				paths.append(Mounts.SCENE % "cierva")
			if not Streaming.ready(paths):
				continue
			var group := herds[i].duplicate()
			group.n = mini(int(group.n) + 1, 12 - active)
			_live[key] = _make_herd(group)
			return # de a una por vez
	for i in flocks.size():
		var key := "b%d" % i
		if not _live.has(key) and not _night() and _inside(flocks[i], at):
			_live[key] = _make_flock(flocks[i])
			return
	# Luciérnagas: una sola nube que se muda al rincón húmedo más cercano.
	var best := Vector2.INF
	if _night() and GameSession.world.weather not in [&"lluvia", &"tormenta"]:
		for q in damp:
			if q.distance_to(at) < 60.0 and (best == Vector2.INF or q.distance_squared_to(at) < best.distance_squared_to(at)):
				best = q
	if best != Vector2.INF and _motes == null:
		_motes = _fireflies()
		add_child(_motes)
	if _motes != null:
		_motes.emitting = best != Vector2.INF
		if best != Vector2.INF:
			_motes.position = Vector3(best.x, _data.height_at(best.x, best.y) + 1.3, best.y)


func _inside(q: Vector2, at: Vector2) -> bool:
	var d := q.distance_to(at)
	return d < NEAR and d > 34.0 # nunca aparecen en la cara


func _floor(q: Vector2) -> Vector3:
	return Vector3(q.x, _data.height_at(q.x, q.y), q.y)


# ------------------------------------------------------------------ manadas

func _make_herd(def: Dictionary) -> Dictionary:
	var node := Node3D.new()
	add_child(node)
	var animals: Array[Dictionary] = []
	for i in (1 if def.kind == &"pantera" else int(def.n)):
		var kind := StringName(def.kind)
		if kind == &"ciervo" and i % 4 != 0: # un macho cada tanto
			kind = &"cierva"
		var look := MountLook.make(kind)
		var size := _rng.randf_range(0.92, 1.06) if kind != &"cierva" else _rng.randf_range(0.8, 0.94)
		look.scale = Vector3.ONE * size
		node.add_child(look)
		var graze: Graze = null
		var bones := look.find_children("*", "Skeleton3D", true, false)
		if not bones.is_empty():
			graze = Graze.new()
			bones[0].add_child(graze)
		for m: Node in look.find_children("*", "GeometryInstance3D", true, false):
			(m as GeometryInstance3D).visibility_range_end = 120.0
		var a := _rng.randf() * TAU
		var q: Vector2 = def.at + Vector2(cos(a), sin(a)) * _rng.randf_range(1.5, float(def.r))
		look.position = _floor(q)
		look.rotation.y = _rng.randf() * TAU
		animals.append({"look": look, "graze": graze, "at": q, "goal": q, "rest": _rng.randf_range(0.0, 6.0), "speed": 0.0, "size": size, "down": 0.0})
	return {"node": node, "home": def.at, "r": def.r, "animals": animals, "scared": 0.0, "away": Vector2.ZERO}


func _herd(g: Dictionary, player: Vector2, delta: float) -> void:
	g.scared -= delta
	for a: Dictionary in g.animals:
		if (a.at as Vector2).distance_to(player) < SCARE and g.scared <= 0.0:
			g.scared = 7.0
			g.away = ((a.at as Vector2) - player).normalized()
			for b: Dictionary in g.animals:
				b.rest = _rng.randf_range(0.0, 0.5)
				b.goal = (b.at as Vector2) + (g.away as Vector2).rotated(_rng.randf_range(-0.6, 0.6)) * _rng.randf_range(34.0, 50.0)
	for a: Dictionary in g.animals:
		var look: MountLook = a.look
		a.rest -= delta
		var to: Vector2 = a.goal - a.at
		var top := 0.0
		if a.rest <= 0.0 and to.length() > 0.8:
			top = 8.5 if g.scared > 0.0 else 1.1
		elif a.rest <= 0.0:
			a.rest = _rng.randf_range(5.0, 16.0)
			var home: Vector2 = g.home
			var next := home + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.0, float(g.r))
			if g.scared <= 0.0 and (a.at as Vector2).distance_to(player) > SCARE + 5.0 and home.distance_to(player) > SCARE + float(g.r):
				a.goal = next
		a.speed = move_toward(a.speed, top, delta * 9.0)
		if a.speed > 0.05:
			var want := atan2(-to.x, -to.y)
			look.rotation.y = lerp_angle(look.rotation.y, want, 1.0 - exp(-delta * 5.0))
			var step := Vector2(-sin(look.rotation.y), -cos(look.rotation.y)) * float(a.speed) * delta
			var next: Vector2 = a.at + step
			var climb := _data.height_at(next.x, next.y) - _data.height_at(a.at.x, a.at.y)
			var water := not _data.surface.is_empty() and _data.surface[_data.index_at(next.x, next.y)] == 4
			if water or absf(climb) > step.length() * 1.3 + 0.02: # pared o barranco: por otro lado
				a.goal = (a.at as Vector2) + to.rotated(1.2 if look.get_instance_id() % 2 else -1.2)
			else:
				a.at = next
		look.position = look.position.lerp(_floor(a.at), minf(delta * 12.0, 1.0))
		look.position.x = a.at.x
		look.position.z = a.at.y
		look.gait(float(a.speed) / float(a.size), delta)
		a.down = move_toward(a.down, 1.0 if a.speed < 0.05 and g.scared <= 0.0 and fmod(a.rest, 7.0) > 1.6 else 0.0, delta * 0.9)
		if a.graze != null:
			(a.graze as Graze).down = smoothstep(0.0, 1.0, a.down)


# ------------------------------------------------------------------ aves y mariposas

static func _wings() -> ArrayMesh:
	if _bird != null:
		return _bird
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := func(a: Array, b: Array, c: Array) -> void:
		for q: Array in [a, b, c]:
			st.set_uv(Vector2(q[1], 0))
			st.set_color(Color.WHITE)
			st.add_vertex(q[0])
	# Cuerpo: dos rombos cruzados, cola y pico.
	for up: Vector3 in [Vector3(0, 0.075, 0), Vector3(0.06, 0, 0)]:
		tri.call([Vector3(0, 0, -0.2), 0.0], [up, 0.0], [-up, 0.0])
		tri.call([Vector3(0, 0, 0.2), 0.0], [-up, 0.0], [up, 0.0])
	tri.call([Vector3(0, 0.01, 0.12), 0.0], [Vector3(-0.06, 0, 0.32), 0.0], [Vector3(0.06, 0, 0.32), 0.0])
	for s: float in [-1.0, 1.0]:
		var root := [Vector3(s * 0.02, 0.02, -0.09), 0.02]
		var back := [Vector3(s * 0.02, 0.02, 0.1), 0.02]
		var mid := [Vector3(s * 0.24, 0.02, -0.12), 0.5]
		var mid_b := [Vector3(s * 0.22, 0.02, 0.08), 0.5]
		var tip := [Vector3(s * 0.5, 0.02, 0.03), 1.0]
		tri.call(root, mid, back)
		tri.call(back, mid, mid_b)
		tri.call(mid, tip, mid_b)
	st.generate_normals()
	_bird = st.commit()
	return _bird


func _swarm(count: int, glow: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _wings()
	mm.instance_count = count
	mm.custom_aabb = AABB(Vector3(-60, -20, -60), Vector3(120, 80, 120))
	var mmi := MultiMeshInstance3D.new()
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := MaterialLibrary.shader_material("ave")
	mat.set_shader_parameter(&"brillo", glow)
	mmi.material_override = mat
	return mmi


func _make_flock(home: Vector2) -> Dictionary:
	var n := _rng.randi_range(6, 11)
	var node := _swarm(n, 0.0)
	node.position = _floor(home)
	add_child(node)
	var tone: Color = [Color(0.05, 0.05, 0.07), Color(0.3, 0.29, 0.3), Color(0.32, 0.2, 0.12)][_rng.randi() % 3]
	var birds: Array[Dictionary] = []
	for i in n:
		var q := home + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.5, 5.5)
		birds.append({"at": _floor(q) + Vector3(0, 0.06, 0) - node.position, "v": Vector3.ZERO, "yaw": _rng.randf() * TAU, "hop": _rng.randf_range(0.2, 3.0), "wait": 0.0})
		node.multimesh.set_instance_color(i, tone.lightened(_rng.randf() * 0.12))
	return {"node": node, "home": home, "birds": birds, "up": 0.0, "span": _rng.randf_range(0.68, 1.5)}


func _flock(g: Dictionary, player: Vector2, delta: float) -> void:
	var node: MultiMeshInstance3D = g.node
	if g.up >= 14.0:
		return
	if g.up <= 0.0 and (g.home as Vector2).distance_to(player) < 11.0:
		g.up = 0.01
		var away := ((g.home as Vector2) - player).normalized()
		for b: Dictionary in g.birds:
			var d := away.rotated(_rng.randf_range(-0.8, 0.8)) * _rng.randf_range(4.5, 7.0)
			b.v = Vector3(d.x, _rng.randf_range(3.5, 5.5), d.y)
			b.wait = _rng.randf_range(0.0, 0.45)
		AudioService.play(&"aleteo", node.global_position + Vector3(0, 0.5, 0), 0.12, -4.0)
	if g.up > 0.0:
		g.up += delta
	for i in (g.birds as Array).size():
		var b: Dictionary = g.birds[i]
		var flying: bool = g.up > float(b.wait) and g.up > 0.0
		if flying:
			b.at += b.v * delta
			b.v.y = lerpf(b.v.y, 0.4, delta * 0.35)
			b.v = (b.v as Vector3).rotated(Vector3.UP, delta * 0.22 * (1.0 if i % 2 else 0.6))
			b.yaw = atan2(-b.v.x, -b.v.z)
		else:
			b.hop -= delta
			if b.hop <= 0.0:
				b.hop = _rng.randf_range(0.6, 3.5)
				b.yaw += _rng.randf_range(-1.2, 1.2)
				var q: Vector3 = node.position + b.at + Vector3(-sin(b.yaw), 0, -cos(b.yaw)) * 0.25
				b.at = Vector3(q.x, _data.height_at(q.x, q.z) + 0.06, q.z) - node.position
		var pitch := clampf(b.v.y * 0.12, -0.3, 0.6) if flying else 0.0
		var bank := -0.16 if flying else 0.0
		var size := 0.66 * float(g.span) * (1.0 - smoothstep(10.0, 14.0, float(g.up)))
		node.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(pitch, b.yaw, bank)).scaled(Vector3.ONE * size), b.at))
		var flap := 1.0 - 0.84 * smoothstep(2.0, 4.0, float(g.up)) * smoothstep(-0.5, 0.4, sin(float(g.up) * 2.2 + i))
		node.multimesh.set_instance_custom_data(i, Color(i * 0.137, flap if flying else 0.0, 0.0 if flying else 1.0, 0.36 / float(g.span)))
	node.visible = g.up < 14.0 # ya son un punto


func _flutter(player: Vector2, delta: float) -> void:
	var where := Vector3.ZERO
	if not _night() and GameSession.world.weather not in [&"lluvia", &"tormenta"]:
		for m in meadows:
			if Vector2(m.x, m.y).distance_to(player) < m.z + 4.0:
				where = m
	if where == Vector3.ZERO:
		if _butterflies != null:
			_butterflies.visible = false
		return
	if _butterflies == null:
		_butterflies = _swarm(14, 0.06)
		add_child(_butterflies)
		for i in 14:
			_butterflies.multimesh.set_instance_color(i, [Color(0.95, 0.72, 0.2), Color(0.85, 0.88, 0.95), Color(0.35, 0.5, 0.9), Color(0.9, 0.42, 0.2)][i % 4])
			_dance.append(Vector4.ZERO)
	_butterflies.visible = true
	_butterflies.position = _floor(player)
	var t := Time.get_ticks_msec() * 0.001
	for i in _dance.size():
		var d := _dance[i]
		var q := Vector2(d.x, d.y)
		if where != _garden or q.distance_to(player) > 17.0:
			q = player + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(4.0, 15.0)
			d.z = _rng.randf() * TAU
		d.z += sin(t * 1.7 + i * 2.3) * delta * 3.0
		q += Vector2.from_angle(d.z) * delta * 1.1
		d.x = q.x
		d.y = q.y
		_dance[i] = d
		var y := _data.height_at(q.x, q.y) + 0.75 + sin(t * 1.3 + i) * 0.35 + sin(t * 4.1 + i * 1.7) * 0.12
		var frame := Transform3D(Basis.from_euler(Vector3(0.25, -d.z - PI * 0.5, 0)).scaled(Vector3(0.16, 0.16, 0.13)), Vector3(q.x, y, q.y) - _butterflies.position)
		_butterflies.multimesh.set_instance_transform(i, frame)
		_butterflies.multimesh.set_instance_custom_data(i, Color(i * 0.21, 1.25, 0.0, 0.5))
	_garden = where


func _fireflies() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 46
	p.lifetime = 7.0
	p.preprocess = 4.0
	p.visibility_aabb = AABB(Vector3(-16, -3, -16), Vector3(32, 8, 32))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(13, 1.1, 13)
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 0.1
	pm.initial_velocity_max = 0.4
	pm.spread = 180.0
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 3.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.12, 0.3, 0.45, 0.6, 0.85, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.1), Color(1, 1, 1, 1), Color(1, 1, 1, 0.15), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture1D.new()
	tex.gradient = ramp
	pm.color_ramp = tex
	p.process_material = pm
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var dot := GradientTexture2D.new()
	dot.gradient = g
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(0.5, 0.0)
	dot.width = 32
	dot.height = 32
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = dot
	m.albedo_color = Color(1.6, 2.1, 0.6)
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.13
	q.material = m
	p.draw_pass_1 = q
	return p

extends Node3D
## Regiones separadas del continente: una sola en memoria, coordenadas locales.
const IDS := [&"desierto_cristal",&"cumbres_eternas",&"pantano_almas",&"archipielago",&"calcinadas",&"sumergido",&"dimension_vacio"]
const LORDS := [&"titan_sepultado",&"guardian_tiempo",&"corazon_bosque",&"reina_reflejos",&"heraldo_eclipse",&"coleccionista_almas",&"arquitecto_vacio",&"gemelos_abismo"]
const FLOORS := ["arena_cristal","nieve","barro","pasto_tierra","ceniza","marmol_aguja","obsidiana"]
const ROCKS := ["cristal","roca_helada","corteza_muerta","piedra_rustica","obsidiana","bronce","cristal"]
const HUES := ["ffc375","b5deff","67c48a","c4ffff","ff6022","32e4db","b080ff"]
var region_id: StringName
var zone: int
var rng := RandomNumberGenerator.new()
var mats := {}
var danger: Array[Vector3] = []
var crystals: Array[Vector3] = []
var recharge := 0.0
var floating: Array[Node3D] = []
var school: Array[Node3D] = []
var elapsed := 0.0
var tick := 0.0
var storm: GPUParticles3D
var rock: Color

func entry(_id: StringName) -> Transform3D:
	return Transform3D(Basis.IDENTITY,Vector3(0,0.2,78))

func height_at(_x: float, _z: float) -> float:
	return 0.0

func _mat(key: String, glow := false) -> StandardMaterial3D:
	var id := key + str(glow)
	if mats.has(id):
		return mats[id]
	var m := StandardMaterial3D.new()
	var path := "res://assets/textures/pbr/" + key
	m.albedo_texture = load(path + "_albedo.png")
	m.metallic_texture = load(path + "_orm.png")
	m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.metallic = 1
	MaterialLibrary.relieve(m, key, true)
	m.uv1_scale = Vector3.ONE * 0.23
	if glow:
		m.emission_enabled = true
		m.emission = rock
		m.emission_energy_multiplier = 1.35
	mats[id] = m
	return m

func _mesh(mesh: PrimitiveMesh, at: Vector3, key: String, glow := false) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = _mat(key,glow)
	n.position = at
	add_child(n)
	return n

func _box(at: Vector3, dims: Vector3, key: String) -> StaticBody3D:
	var body := Props.solid(dims)
	body.position = at - Vector3.UP * dims.y
	add_child(body)
	var b := BoxMesh.new()
	b.size = dims
	var m := MeshInstance3D.new()
	m.mesh = b
	m.material_override = _mat(key)
	m.position.y = dims.y * 0.5
	body.add_child(m)
	return body

func _spire(at: Vector3, h: float, radius: float, glow := false) -> MeshInstance3D:
	var mesh := Props.drum(radius * (0.22 if zone != 5 else 0.84),radius,h)
	mesh.radial_segments = 7
	var m := _mesh(mesh,at + Vector3.UP*h*0.5,ROCKS[zone],glow)
	m.rotation.y = rng.randf_range(0,TAU)
	if zone == 0 or zone == 6:
		m.rotation.z = rng.randf_range(-0.3,0.3)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_convex_shape()
	body.add_child(shape)
	m.add_child(body)
	return m

func _ready() -> void:
	zone = IDS.find(region_id)
	rock = Color(HUES[zone])
	rng.seed = hash(region_id)
	var land := Database.get_def(&"region",region_id) as RegionDefinition
	# La plataforma norte contiene la arena, la sur el acceso. El este baja a las galerías.
	if zone == 3:
		for z in [-72,0,72]:
			_box(Vector3(0,0,z),Vector3(54,4,54),FLOORS[zone])
			_mesh(Props.drum(27,4,29),Vector3(0,-18,z),"roca")
		for z in [-36,36]:
			_box(Vector3(0,0,z),Vector3(5,1,18),"madera_tabla")
		for x in [-64,64]:
			_box(Vector3(x,0,0),Vector3(30,4,30),"losa")
			_box(Vector3(signi(x)*38,0,0),Vector3(22,1,4),"madera_tabla")
			_mesh(Props.drum(15,2,16),Vector3(x,-12,0),"roca")
			_spire(Vector3(x,0,-6),15,3,true)
	else:
		_box(Vector3(-30,0,0),Vector3(156,3,216),FLOORS[zone])
		_box(Vector3(84,0,-24),Vector3(72,3,168),FLOORS[zone])
		_ruins()
		_relief()
		for i in 52:
			var angle := i*TAU/52
			var edge := Vector3(cos(angle),0,sin(angle))*rng.randf_range(113,135)
			var h := rng.randf_range(12,37)*(2.4 if zone == 1 else 1.0)
			_spire(edge,h,13.0)
			if zone == 4 and i%5==0:
				_mesh(Props.drum(3.2,3.0,1.1),edge+Vector3.UP*h,"obsidiana",true)
				_smoke(edge+Vector3.UP*h)
		for i in 36:
			var at := Vector3(rng.randf_range(22,92)*(-1 if i%2==0 else 1),0,rng.randf_range(-90,51))
			var h := rng.randf_range(4,17)
			if zone == 6 and at.distance_to(Vector3(-73,0,12)) < 23:
				continue
			var n := _spire(at,h,rng.randf_range(1.3,3.2),i%6==0)
			if zone == 2:
				_mesh(Props.ball(h*0.37),at+Vector3.UP*h,"musgo")
			if zone == 5:
				_mesh(Props.drum(3,3,0.7),at+Vector3.UP*h,"oro")
			if zone == 6 and i%3==0:
				n.position.y += 9
				floating.append(n)
	if zone == 0:
		for at: Vector3 in [Vector3(7,0,38),Vector3(-8,0,2),Vector3(6,0,-45)]:
			_spire(at,3.2,0.75,true)
			crystals.append(at)
	_scatter()
	if zone in [2,4]:
		for i in 7:
			var at := Vector3(11 if i%2 else -11,0,-44+i*16)
			danger.append(at)
			_mesh(Props.drum(8,8,0.09),at,"obsidiana" if zone==4 else "musgo",true)
	if zone == 5:
		for z in [-45,0,45]:
			_box(Vector3(0,10,z),Vector3(35,1,6),"piedra_tallada")
			for x in [-15,15]:
				_box(Vector3(x,9,z),Vector3(3,9,4),"marmol_aguja")
			var dome := _mesh(Props.ball(9),Vector3(0,10,z),"bronce")
			dome.scale.y = 0.65
		var surface := _mesh(Props.drum(180,180,1),Vector3(0,47,0),"cristal")
		surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in 18:
			var fish := _mesh(Props.ball(0.5),Vector3.ZERO,"bronce")
			fish.scale = Vector3(0.5,0.9,2.8)
			var fin := MeshInstance3D.new()
			fin.mesh = Props.drum(0.45,0.06,0.34)
			fin.material_override = _mat("oro")
			fin.rotation.x = PI/2
			fin.position.z = 0.52
			fish.add_child(fin)
			school.append(fish)
	if zone in [0,1,5]:
		_particles()
	if zone == 6:
		var field := Area3D.new()
		field.gravity_space_override = Area3D.SPACE_OVERRIDE_REPLACE
		field.gravity = 3.2
		field.add_child(Props.shape(Vector3(340,260,340),Vector3(0,55,0)))
		add_child(field)
	_walkable()
	for side in [-1,1]:
		var chest := Chest.new()
		chest.tier = "oculto"
		chest.level = land.level_min
		chest.uid = StringName("%s/relicario_%d" % [region_id,side])
		chest.position = Vector3(side*64,0,4) if zone == 3 else Vector3(85+side*15,-12,26)
		add_child(chest)
	var level := clampi(GameSession.character.level,land.level_min,land.level_max)
	for i in 6:
		var at := Vector3(9 if i%2 else -9,0.15,[59,52,14,2,-12,-52][i])
		EnemyFactory.spawn(StringName(land.enemies[0].id),level,at,{"parent":self})
	EnemyFactory.spawn(LORDS[zone],level,Vector3(0,0.15,-75),{"parent":self,"arena_radius":21.0})
	if zone == 6:
		EnemyFactory.spawn(LORDS[7],level,Vector3(-73,0.15,12),{"parent":self,"arena_radius":22.0})

# Por dónde se camina sale de lo que de verdad choca (relieve, agujas, puentes, rampas), horneado en otro hilo.
func _walkable() -> void:
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.cell_size = 0.4
	nm.cell_height = 0.2
	nm.agent_radius = 0.4
	nm.agent_height = 2.0
	nm.agent_max_climb = 0.4
	var map := get_world_3d().navigation_map # una mazmorra deja otra grilla en el mapa
	NavigationServer3D.map_set_cell_size(map, nm.cell_size)
	NavigationServer3D.map_set_cell_height(map, nm.cell_height)
	var data := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, data, self)
	var done := [false]
	NavigationServer3D.bake_from_source_geometry_data_async(nm, data, func() -> void: done[0] = true)
	while not done[0]:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	var network := NavigationRegion3D.new() # con la malla puesta antes de entrar: si no, a veces el mapa no se entera
	network.name = "Navegacion"
	network.navigation_mesh = nm
	add_child(network)

# Relieve fuera del camino de los encuentros. Las mismas caras sirven al dibujo y a la física.
func _relief() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var noise := FastNoiseLite.new()
	noise.seed = zone + 12
	noise.frequency = 0.045
	var heights := PackedVector3Array()
	for j in 55:
		for i in 55:
			var x := float(i*4-108)
			var z := float(j*4-108)
			var blend := smoothstep(18.0,65.0,absf(x))
			if x>30 and z>42:
				blend *= 1.0-smoothstep(42.0,58.0,z)
			if zone==6:
				blend *= smoothstep(22.0,38.0,Vector2(x+73,z-12).length())
			var wave := absf(noise.get_noise_2d(x,z))
			var y: float = blend * (0.3+wave) * [7.0,18.0,1.4,0.0,6.0,2.5,5.0][zone] - 0.08
			heights.append(Vector3(x,y,z))
	for j in 54:
		for i in 54:
			if (i>=39 and j>=42) or (i>=23 and i<=30):
				continue
			var start := j*55+i
			for d: int in [0,1,56,0,56,55]:
				var point := heights[start+d]
				st.set_uv(Vector2(point.x,point.z)*0.2)
				st.add_vertex(point)
	st.index()
	st.generate_normals()
	st.generate_tangents()
	var hill := MeshInstance3D.new()
	hill.mesh = st.commit()
	hill.material_override = _mat(FLOORS[zone])
	add_child(hill)
	hill.create_trimesh_collision()

func _ruins() -> void:
	# Rampa abierta al sur, dos cámaras bajo el suelo oriental y un corredor transversal.
	_box(Vector3(84,-12,33),Vector3(72,2,54),"losa_rota")
	_box(Vector3(84,-12,80),Vector3(72,2,40),"losa_rota")
	var stair := _box(Vector3(61,-6,80),Vector3(27,1,8),"piedra_tallada")
	stair.rotation.z = -atan(0.5)
	# Dos pasos laterales comunican las cámaras también por el norte.
	_box(Vector3(88,-3,34),Vector3(2,9,32),"piedra_sillar")
	for x in [55,113]:
		_box(Vector3(x,-3,30),Vector3(2,9,48),"piedra_sillar")
	for x in [70,101]:
		for z in [17,44]:
			_box(Vector3(x,-3,z),Vector3(4,9,4),"bronce")
			_spire(Vector3(x+4,-12,z),3,0.7,true)
	_box(Vector3(84,-3,6),Vector3(60,9,2),"ladrillo_oscuro")
	_box(Vector3(84,0,94),Vector3(72,12,2),"roca")
	_box(Vector3(118,0,76),Vector3(2,12,34),"roca")
	for x in [65,99]:
		_mesh(Props.ball(1.0),Vector3(x,-7,32),"cristal",true)
		add_child(Props.light(rock,4.0,22,Vector3(x,-6,32)))

func _smoke(at: Vector3) -> void:
	var plume := GPUParticles3D.new()
	plume.position = at
	plume.amount = 24
	plume.lifetime = 4
	plume.visibility_aabb = AABB(Vector3(-10,-2,-10),Vector3(27,40,20))
	var smoke := ParticleProcessMaterial.new()
	smoke.gravity = Vector3(1.2,1.0,0)
	smoke.direction = Vector3.UP
	smoke.spread = 18
	smoke.initial_velocity_min = 4
	smoke.initial_velocity_max = 6
	smoke.scale_min = 0.3
	smoke.scale_max = 1.4
	plume.process_material = smoke
	plume.draw_pass_1 = Props.ball(2.0)
	plume.material_override = _mat("ceniza")
	add_child(plume)

func _scatter() -> void:
	# Detalle de suelo agrupado en una sola llamada de dibujo.
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	var shard := Props.drum(0.04,0.28,1.0)
	shard.radial_segments = 5
	batch.mesh = shard
	batch.instance_count = 410
	for i in batch.instance_count:
		var x := rng.randf_range(4.0,17.0)*(-1 if i%2 else 1)
		var z := rng.randf_range(-93,94)
		if zone == 3:
			z = [-72,0,72][i%3] + rng.randf_range(-23,23)
		var h := rng.randf_range(0.1,0.65)
		var rot := Basis(Vector3.UP,rng.randf_range(0,TAU))*Basis(Vector3.RIGHT,rng.randf_range(-0.55,0.55))
		batch.set_instance_transform(i,Transform3D(rot.scaled(Vector3(0.7,h,0.7)),Vector3(x,h*0.34,z)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = batch
	node.material_override = _mat(ROCKS[zone])
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _particles() -> void:
	storm = GPUParticles3D.new()
	storm.amount = 480
	storm.lifetime = 3
	storm.visibility_aabb = AABB(Vector3(-45,-30,-45),Vector3(90,60,90))
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(22,12,22)
	m.gravity = Vector3(0,2,0) if zone==5 else Vector3(5,-3,0)
	m.direction = Vector3.UP if zone==5 else Vector3.RIGHT
	m.initial_velocity_min = 1 if zone==5 else 5
	m.initial_velocity_max = 3 if zone==5 else 10
	m.color = rock
	storm.process_material = m
	storm.draw_pass_1 = Props.ball(0.045)
	add_child(storm)

func _physics_process(delta: float) -> void:
	var p := GameSession.player
	if not is_instance_valid(p):
		return
	elapsed += delta
	for i in school.size():
		var a := elapsed * 0.19 + i * 0.09
		var next := Vector3(cos(a)*(30+i%4),17+i%5+sin(3*a),sin(a)*42)
		if school[i].position.distance_squared_to(next)>0.000001:
			school[i].look_at(next)
		school[i].position = next
	for i in floating.size():
		floating[i].rotation.y = elapsed*0.3+i
	if storm:
		storm.position = p.global_position
		storm.emitting = zone==5 or (SettingsService.get_value(&"video",&"dynamic_weather") and fmod(elapsed,65)<32)
	if p.global_position.y < -22 or p.global_position.length() > 168:
		p.place(entry(&"inicio"))
		p.velocity = Vector3.ZERO
	tick -= delta
	if tick > 0:
		return
	tick = 1.0
	if elapsed >= recharge:
		for at in crystals:
			if at.distance_to(p.global_position) < 3.5:
				var actor := GameSession.player_combatant()
				if actor and actor.health < actor.max_health():
					actor.heal(actor.max_health()*0.12)
					recharge = elapsed + 30.0
					EventBus.toast.emit("Resonancia del cristal · Vida restaurada",&"bien")
				break
	for at in danger:
		if at.distance_to(p.global_position) < 8 and p.global_position.y < 1:
			var c := GameSession.player_combatant()
			if c:
				c.receive(HitInfo.make(null,c.max_health()*0.045,&"fuego" if zone == 4 else &"veneno",[&"dot"]))
			break

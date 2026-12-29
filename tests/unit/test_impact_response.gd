extends "res://tests/test_case.gd"
const Impact := preload("res://src/magic/vfx/impact_response.gd")

class Meadow extends Region:
	func height_at(_x: float, _z: float) -> float:
		return 0.0
	func surface_at(x: float, _z: float) -> StringName:
		return &"agua" if x < -5 else &"tierra"

func _field(view: SubViewport) -> Impact:
	view.own_world_3d = true
	tree.root.add_child(view)
	_nodes.append(view)
	var camera := Camera3D.new()
	camera.position = Vector3(0,3.7,5)
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("302416")
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color.WHITE
	view.add_child(camera)
	camera.look_at(Vector3.ZERO)
	var world := World.new()
	for label in ["actors","effects","drops"]:
		var bucket := Node3D.new()
		bucket.name = label
		world.add_child(bucket)
	view.add_child(world)
	var land := Meadow.new()
	land.piecemeal = true
	world.level_root = land
	world.add_child(land)
	return tree.get_first_node_in_group(&"impact_response") as Impact

func test_fire_field() -> void:
	eq(Impact._spark().get_surface_count(),1,"corte crítico")
	var response := _field(SubViewport.new())
	response.blast(Vector3.LEFT*6,4.0,&"fuego")
	response.blast(Vector3.UP*2,4.0,&"fuego")
	response.blast(Vector3.RIGHT*50,4.0,&"fuego")
	eq(response.ages,Vector4.ZERO,"sin quemar agua, edificios ni impactos lejanos")
	response.blast(Vector3.ZERO,4.0,&"hielo")
	eq(response.ages,Vector4.ZERO,"sin quemar con hielo")
	response._process(0.25)
	eq(response.front,3.0,"frente expansivo")
	response._process(0.3)
	eq(response.reach,0.0,"sin onda residual")
	GameSession.world.weather = &"despejado"
	response.blast(Vector3.ZERO,4.0,&"fuego")
	response._process(2.0)
	response.singe(Vector3.RIGHT*0.3,1.0)
	eq(response.radii.length(),4.0,"una sola zona sin encogerse al repetir")
	ok(response.ages.length()>0.5,"continúa chamuscado")
	for i in range(1,5):
		response.singe(Vector3.FORWARD*i*2,1.5)
		response._process(0.2)
	eq(response.radii.length(),3.0,"se recicla la más antigua")
	GameSession.world.weather = &"lluvia"
	response._process(3.3)
	eq(response.ages,Vector4.ZERO,"recupera antes bajo lluvia")
	response.blast(Vector3.ZERO,2.0,&"fuego")
	response.reset_field()
	ok(response.ages==Vector4.ZERO and not response.is_processing(),"limpio al salir")

func test_fire_explosion() -> void:
	var response := _field(SubViewport.new())
	var world := response.get_parent() as World
	var ground := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = WorldBoundaryShape3D.new()
	ground.add_child(collision)
	world.add_child(ground)
	await tree.physics_frame
	await tree.physics_frame
	SpellVfx.root_override = world.effects
	SpellVfx.gear_burst(&"fuego", Vector3.UP*0.6, 3.0)
	SpellVfx.root_override = null
	eq(response.ages,Vector4.ZERO,"antes del estallido")
	for node in world.effects.get_children():
		if node is VfxNode:
			node.advance(0.1)
	ok(response.ages.length()>0.0 and response.reach>0.0,"explosión sobre una superficie real")
	eq(response.radii.length(),3.0,"se conserva el radio de la explosión")
	world.clear()
	eq(response.ages,Vector4.ZERO,"no se arrastran efectos al próximo mapa")

func test_grass_frames() -> void:
	if DisplayServer.get_name()=="headless":
		ok(ResourceLoader.exists(GrassField.MESH),"modelo disponible para la prueba gráfica")
		return
	var view := SubViewport.new()
	view.size = Vector2i(640,360)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var response := _field(view)
	var grass := GrassField.new()
	var terrain := Terrain.new()
	terrain.name = "Terrain"
	view.add_child(terrain)
	view.add_child(grass)
	grass.set_process(false)
	var blades := MultiMesh.new()
	blades.transform_format = MultiMesh.TRANSFORM_3D
	blades.mesh = GrassField._mesh
	blades.instance_count = 40*30
	for i in blades.instance_count:
		var p := Vector3((i%40-20)*0.34,0,(floori(i/40.0)-15)*0.34)
		blades.set_instance_transform(i,Transform3D(Basis(Vector3.UP, i*2.38),p))
	var field := MultiMeshInstance3D.new()
	field.multimesh = blades
	view.add_child(field)
	var frames: Array[Image] = []
	GameSession.world.weather = &"despejado"
	RenderingServer.global_shader_parameter_set(&"g_viento",Vector4.ZERO)
	for step: float in [0.0,0.65,2.4,5.1]:
		if step == 0.65:
			response.blast(Vector3.ZERO,3.0,&"fuego")
			response.set_process(false)
		response._process(step)
		await tree.process_frame
		await RenderingServer.frame_post_draw
		var pic := view.get_texture().get_image()
		pic.save_png("res://build/pasto_%d.png"%frames.size())
		frames.append(pic)
	for i in 3:
		ok(frames[i].get_data()!=frames[i+1].get_data(),"transición visible "+str(i))
	eq(response.ages,Vector4.ZERO,"vuelve a crecer")
	ok(frames[0].get_data()==frames[3].get_data(),"recupera el aspecto original")

func test_cast_frames() -> void:
	if DisplayServer.get_name()=="headless":
		ok(true,"requiere render gráfico")
		return
	var view := SubViewport.new()
	view.size = Vector2i(960,800)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	tree.root.add_child(view)
	_nodes.append(view)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10.0
	camera.position.z = 8
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color.BLACK
	view.add_child(camera)
	var c := GameSession.character
	c.level = 100
	var total := 0
	for role: String in SpellFactory.Kit.DISCIPLINES:
		c.hero_class = role
		var batch := Node3D.new()
		view.add_child(batch)
		for i in 30:
			var parts := SpellFactory.Kit.key(role,i).split(".")
			var spec := SpellFactory.build(parts[0],parts[1],parts[2],null,c)
			var n := VfxNode.new()
			batch.add_child(n)
			n.set_process(false)
			n.position = Vector3(2*(i%6)-5,4-2*floori(i/6.0),0)
			SpellVfx.Art.attach(n,spec,"cast",0.58)
		var first: Image
		for frame in 2:
			for node in batch.get_children():
				node.advance(0.105)
			await tree.process_frame
			await RenderingServer.frame_post_draw
			var pic := view.get_texture().get_image()
			if frame == 0:
				first = pic
				pic.save_png("res://build/tecnicas_"+role+".png")
				continue
			for i in 30:
				var box := Rect2i((i%6)*160+6,floori(i/6.0)*160+6,148,148)
				var a := first.get_region(box)
				var b := pic.get_region(box)
				a.convert(Image.FORMAT_RGB8)
				b.convert(Image.FORMAT_RGB8)
				ok(a.get_data()!=b.get_data(),role+" sin cambio visible "+str(i))
				total += 1
		batch.queue_free()
		await tree.process_frame
	eq(total,180,"todas las técnicas")
	print("Técnicas renderizadas: ",total)

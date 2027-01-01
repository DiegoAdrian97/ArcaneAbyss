
extends Node

const TILE_METERS := 512.0
const TILE_RESOLUTION := 1024

const WORLD_X := -4096.0
const WORLD_Z := -3328.0
const WORLD_SIZE := 8192.0

const TILE_COUNT := 16
const CAMERA_HEIGHT := 3000.0



# Margen de carga alrededor de cada captura.
const LOAD_MARGIN := 128.0

const OUTPUT := "user://map_baker/sectores/"

var viewport: SubViewport
var camera: Camera3D

var continent: Continent
var _hidden_nodes: Array[Node3D] = []
var baking := false
var _visibility_backup: Dictionary = {}
var previous_stream := true


func setup(land: Continent) -> void:

	continent = land

	process_mode = Node.PROCESS_MODE_ALWAYS

	viewport = SubViewport.new()

	viewport.size = Vector2i(
		TILE_RESOLUTION,
		TILE_RESOLUTION
	)

	viewport.world_3d = continent.get_world_3d()

	viewport.transparent_bg = false

	viewport.render_target_update_mode = \
		SubViewport.UPDATE_DISABLED

	viewport.render_target_clear_mode = \
		SubViewport.CLEAR_MODE_ALWAYS

	add_child(viewport)

	camera = Camera3D.new()

	camera.projection = \
		Camera3D.PROJECTION_ORTHOGONAL

	camera.keep_aspect = Camera3D.KEEP_HEIGHT

	camera.size = TILE_METERS

	camera.near = 0.1
	camera.far = 12000.0

	viewport.add_child(camera)

	camera.rotation_degrees = Vector3(
		-90.0,
		0.0,
		0.0
	)

	camera.current = true

	_configure_environment()


func _configure_environment() -> void:

	var environment := Environment.new()

	environment.background_mode = \
		Environment.BG_COLOR

	environment.background_color = \
		Color(0.18, 0.30, 0.38)

	environment.ambient_light_source = \
		Environment.AMBIENT_SOURCE_COLOR

	environment.ambient_light_color = \
		Color(0.95, 0.95, 0.92)

	environment.ambient_light_energy = 0.8

	environment.fog_enabled = false
	environment.volumetric_fog_enabled = false

	environment.glow_enabled = false

	environment.tonemap_mode = \
		Environment.TONE_MAPPER_LINEAR

	camera.environment = environment


func tile_area(x: int, z: int) -> Rect2:

	return Rect2(
		WORLD_X + x * TILE_METERS,
		WORLD_Z + z * TILE_METERS,
		TILE_METERS,
		TILE_METERS
	)


func tile_path(x: int, z: int) -> String:

	return OUTPUT + "tile_%02d_%02d.png" % [
		x,
		z
	]

func _disable_visibility_limits(root: Node) -> void:
	# El suelo necesita sus rangos para elegir un solo nivel por parcela.
	if root is Terrain:
		return

	for child in root.get_children():

		if child is GeometryInstance3D:

			var geometry := child as GeometryInstance3D

			if not _visibility_backup.has(geometry):

				_visibility_backup[geometry] = [
					geometry.visibility_range_begin,
					geometry.visibility_range_end
				]

			geometry.visibility_range_begin = 0.0
			geometry.visibility_range_end = 0.0

		_disable_visibility_limits(child)


func _restore_visibility_limits() -> void:

	for geometry in _visibility_backup:

		if not is_instance_valid(geometry):
			continue

		var values: Array = _visibility_backup[geometry]

		geometry.visibility_range_begin = values[0]
		geometry.visibility_range_end = values[1]

	_visibility_backup.clear()

func capture_tile(x: int, z: int) -> Error:

	if x < 0 or z < 0:
		return ERR_INVALID_PARAMETER

	if x >= TILE_COUNT or z >= TILE_COUNT:
		return ERR_INVALID_PARAMETER

	var area := tile_area(x, z)

	var prepared := await continent.prepare_map_area(
		area.grow(LOAD_MARGIN)
	)

	if not prepared:
		return ERR_CANT_CREATE

	# Ocultar personajes y efectos temporales.
	_hide_dynamic_objects(continent)

	# Desactivar limites de visibilidad.
	_disable_visibility_limits(continent)

	var center := area.get_center()

	camera.global_position = Vector3(
		center.x,
		CAMERA_HEIGHT,
		center.y
	)

	# Esperar la incorporacion de las mallas.
	await get_tree().process_frame
	await get_tree().process_frame

	viewport.render_target_update_mode = \
		SubViewport.UPDATE_ONCE

	await RenderingServer.frame_post_draw

	var image := viewport.get_texture().get_image()

	if image == null or image.is_empty():
		return ERR_CANT_CREATE

	var directory := ProjectSettings.globalize_path(
		OUTPUT
	)

	var error := DirAccess.make_dir_recursive_absolute(
		directory
	)

	if error != OK:
		return error

	var path := ProjectSettings.globalize_path(
		tile_path(x, z)
	)

	return image.save_png(path)

func _hide_dynamic_objects(root: Node) -> void:

	for child in root.get_children():

		if child is Node3D:

			var node := child as Node3D

			var dynamic := (
				node is CharacterBody3D
				or node is GPUParticles3D
				or node is CPUParticles3D
			)

			if dynamic and node.visible:

				_hidden_nodes.append(node)

				node.hide()

		_hide_dynamic_objects(child)


func _restore_dynamic_objects() -> void:

	for node in _hidden_nodes:

		if is_instance_valid(node):
			node.show()

	_hidden_nodes.clear()

func begin_bake() -> bool:

	if baking:
		return false

	if not is_instance_valid(continent):
		return false

	baking = true

	previous_stream = World.stream

	World.stream = false

	continent.map_baking = true
	continent.mundo.map_baking = true

	return true


func end_bake() -> void:
	_restore_dynamic_objects()
	_restore_visibility_limits()

	World.stream = previous_stream

	if is_instance_valid(continent):
		continent.map_baking = false

		if is_instance_valid(continent.mundo):
			continent.mundo.map_baking = false

	baking = false

func bake_test(x: int, z: int) -> void:

	if not begin_bake():
		return

	print("Map Baker: captura de prueba.")

	var result := await capture_tile(x, z)

	end_bake()

	if result == OK:

		print(
			"Captura guardada: ",
			ProjectSettings.globalize_path(tile_path(x, z))
		)

	else:
		push_error(
			"Error de captura: %s" % result
		)


func bake_all(skip_existing := true) -> void:

	if not begin_bake():
		return

	var total := TILE_COUNT * TILE_COUNT
	var completed := 0

	for z in range(TILE_COUNT):
		for x in range(TILE_COUNT):

			var path := tile_path(x, z)

			if skip_existing and FileAccess.file_exists(path):

				completed += 1

				print(
					"Mosaico existente: ",
					completed,
					"/",
					total
				)

				continue

			var result := await capture_tile(x, z)

			if result != OK:

				push_error(
					"Error en mosaico %d, %d: %s" % [
						x,
						z,
						result
					]
				)

				end_bake()

				return

			completed += 1

			print(
				"Map Baker: %d/%d (%.1f%%)" % [
					completed,
					total,
					100.0 * completed / total
				]
			)

	end_bake()

	print("MAP BAKER FINALIZADO")


func bake_area(area: Rect2) -> void:

	if not begin_bake():
		return

	for z in range(TILE_COUNT):
		for x in range(TILE_COUNT):

			if not tile_area(x, z).intersects(area):
				continue

			var result := await capture_tile(x, z)

			if result != OK:

				push_error("Error al regenerar zona.")

				end_bake()

				return

	end_bake()

	print("Zona regenerada.")

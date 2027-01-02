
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

const OUTPUT := "user://map_baker/uniforme_v1/sectores/"
const LOCK_DIR := "user://map_baker/capture.lock"

var viewport: SubViewport
var camera: Camera3D

var continent: Continent
var snapshot: Node3D
var baking := false
var previous_stream := true
var owns_bake_lock := false
var bake_lock_path := LOCK_DIR

func setup(land: Continent) -> void:

	continent = land

	process_mode = Node.PROCESS_MODE_ALWAYS

	viewport = SubViewport.new()

	viewport.size = Vector2i(
		TILE_RESOLUTION,
		TILE_RESOLUTION
	)

	# Compartir recursos de malla, nunca las instancias del renderer del juego.
	viewport.world_3d = World3D.new()
	viewport.mesh_lod_threshold = 0.5

	viewport.transparent_bg = false

	viewport.render_target_update_mode = \
		SubViewport.UPDATE_DISABLED

	viewport.render_target_clear_mode = \
		SubViewport.CLEAR_MODE_ALWAYS

	add_child(viewport)

	var sun := DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.basis = Basis.looking_at(Vector3(0, -1, -0.42).normalized())
	sun.shadow_enabled = false

	camera = Camera3D.new()
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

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

	environment.tonemap_exposure = 1.0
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

func _clear_snapshot() -> void:
	if is_instance_valid(snapshot):
		snapshot.free()
	snapshot = null


func _effect_material(mat: Material) -> bool:
	if mat is ShaderMaterial:
		var shader := (mat as ShaderMaterial).shader
		if shader != null:
			var path := shader.resource_path
			return path.contains("/vfx/") or path.get_file().get_basename() in [
				"llama", "grieta", "impacto", "rayo", "aura", "portal", "magic"]
	return false


func _copy_geometry(source: GeometryInstance3D, area: Rect2) -> void:
	if not source.is_visible_in_tree() or source.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		return
	var bounds := source.custom_aabb if source.custom_aabb != AABB() else source.get_aabb()
	var box := source.global_transform * bounds
	if not area.intersects(Rect2(box.position.x, box.position.z, box.size.x, box.size.z).grow(1.0)):
		return
	if _effect_material(source.material_override):
		return
	var replica: GeometryInstance3D
	if source is MeshInstance3D:
		var original := source as MeshInstance3D
		if original.mesh == null or original.mesh is ImmediateMesh:
			return
		var mesh_copy := MeshInstance3D.new()
		mesh_copy.mesh = original.mesh
		for i in original.mesh.get_surface_count():
			if _effect_material(original.get_active_material(i)):
				# No descartar el edificio entero por una superficie de efecto.
				mesh_copy.set_surface_override_material(i, _invisible_surface())
			elif original.get_surface_override_material(i) != null:
				mesh_copy.set_surface_override_material(i, original.get_surface_override_material(i))
		replica = mesh_copy
	elif source is MultiMeshInstance3D:
		var batch := (source as MultiMeshInstance3D).multimesh
		if batch == null or batch.mesh == null or batch.instance_count == 0:
			return
		for i in batch.mesh.get_surface_count():
			if _effect_material(batch.mesh.surface_get_material(i)):
				return
		var batch_copy := MultiMeshInstance3D.new()
		batch_copy.multimesh = batch
		replica = batch_copy
	else:
		return
	replica.material_override = source.material_override
	replica.custom_aabb = source.custom_aabb
	replica.transform = source.global_transform
	replica.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	snapshot.add_child(replica)


var _transparent: StandardMaterial3D

func _invisible_surface() -> Material:
	if _transparent == null:
		_transparent = StandardMaterial3D.new()
		_transparent.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_transparent.albedo_color = Color.TRANSPARENT
	return _transparent


func _collect(node: Node, area: Rect2) -> void:
	# La región aérea puede seguir cargada por ser el nivel activo.
	if node is Region and (node as Region).region_id == &"abismo":
		return
	if node is CharacterBody3D or node is RigidBody3D or node is GPUParticles3D or node is CPUParticles3D or node is Viewport:
		return
	if node.is_in_group(&"map_baker_exclude") or node.is_in_group(&"enemies") or node.is_in_group(&"atmosfera"):
		return
	var script := node.get_script() as Script
	if script != null and script.resource_path.begins_with("res://src/magic/"):
		return
	if node is Terrain:
		# Siempre la misma malla por parcela, sin superponer niveles ni tapar huecos manuales.
		for piece in node._coarse:
			if is_instance_valid(piece):
				_copy_geometry(piece, area)
		return
	if node is Vegetation:
		# Segunda malla 3D de cada celda. Nunca tarjetas verticales ni sombras.
		for middle in node.find_children("*", "MultiMeshInstance3D", true, false):
			if middle.has_meta(&"map_baker_middle"):
				_copy_geometry(middle as MultiMeshInstance3D, area)
		return
	if node is MeshInstance3D or node is MultiMeshInstance3D:
		var geometry := node as GeometryInstance3D
		if geometry.visibility_range_begin <= 0.0 and not geometry.has_meta(&"impostor"):
			_copy_geometry(geometry, area)
	for child in node.get_children():
		_collect(child, area)


func capture_tile(x: int, z: int, test := false) -> Error:

	if x < 0 or z < 0:
		return ERR_INVALID_PARAMETER

	if x >= TILE_COUNT or z >= TILE_COUNT:
		return ERR_INVALID_PARAMETER

	if not baking or not is_instance_valid(continent) or not is_instance_valid(viewport) or not is_instance_valid(camera):
		return ERR_UNCONFIGURED

	var area := tile_area(x, z)

	var prepared := await continent.prepare_map_area(
		area.grow(LOAD_MARGIN)
	)

	if not prepared:
		return ERR_CANT_CREATE

	_clear_snapshot()
	snapshot = Node3D.new()
	viewport.add_child(snapshot)
	_collect(continent, area)
	if snapshot.get_child_count() == 0:
		_clear_snapshot()
		return ERR_CANT_CREATE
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
	_clear_snapshot()

	if image == null or image.is_empty() or image.get_size() != Vector2i(TILE_RESOLUTION, TILE_RESOLUTION):
		return ERR_CANT_CREATE

	var directory := ProjectSettings.globalize_path("user://map_baker/pruebas/" if test else OUTPUT)

	var error := DirAccess.make_dir_recursive_absolute(
		directory
	)

	if error != OK:
		return error

	var path := directory.path_join(tile_path(x, z).get_file())

	# Una interrupción no debe dejar un PNG parcial con nombre definitivo.
	var tmp := path + ".part.png"
	error = image.save_png(tmp)
	if error != OK:
		return error
	if not _valid_tile(tmp):
		return ERR_FILE_CORRUPT
	return DirAccess.rename_absolute(tmp, path)


func _valid_tile(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var img := Image.new()
	return img.load(path) == OK and img.get_size() == Vector2i(TILE_RESOLUTION, TILE_RESOLUTION)


func _bake_lock_status() -> String:
	var path := ProjectSettings.globalize_path(bake_lock_path)

	if not DirAccess.dir_exists_absolute(path):
		return "available"

	var owner_path := path.path_join("owner.txt")

	if not FileAccess.file_exists(owner_path):
		return "unknown"

	var content := FileAccess.get_file_as_string(owner_path).strip_edges()

	if not content.is_valid_int():
		return "unknown"

	var pid := content.to_int()

	if pid <= 0:
		return "unknown"

	if pid == OS.get_process_id():
		return "active"

	if OS.is_process_running(pid):
		return "active"

	return "possibly_abandoned"


func _acquire_bake_lock() -> bool:
	if owns_bake_lock:
		return false

	var path := ProjectSettings.globalize_path(bake_lock_path)

	var parent_error := DirAccess.make_dir_recursive_absolute(
		path.get_base_dir()
	)

	if parent_error != OK:
		push_error("Map Baker: no se pudo preparar el bloqueo.")
		return false

	var result := DirAccess.make_dir_absolute(path)

	
	if result != OK:
		var status := _bake_lock_status()

		match status:
			"active":
				push_warning("Map Baker: otra captura tiene el bloqueo.")

			"possibly_abandoned":
				push_warning("Map Baker: posible bloqueo abandonado: " + path)

			"unknown":
				push_warning("Map Baker: propietario del bloqueo desconocido: " + path)

			_:
				push_warning("Map Baker: bloqueo inaccesible: " + path)

		return false


	owns_bake_lock = true

	var owner := FileAccess.open(
		path.path_join("owner.txt"),
		FileAccess.WRITE
	)

	if owner == null:
		_release_bake_lock()
		push_error("Map Baker: no se pudo registrar el propietario.")
		return false

	owner.store_string(str(OS.get_process_id()))
	owner.close()

	return true


func _release_bake_lock() -> void:
	if not owns_bake_lock:
		return

	var path := ProjectSettings.globalize_path(bake_lock_path)
	var owner_path := path.path_join("owner.txt")

	if FileAccess.file_exists(owner_path):
		DirAccess.remove_absolute(owner_path)

	var result := DirAccess.remove_absolute(path)

	if result != OK:
		push_warning("Map Baker: no se pudo eliminar el bloqueo.")

	owns_bake_lock = false



func begin_bake() -> bool:
	if baking:
		return false

	if not is_instance_valid(continent):
		return false

	if not is_instance_valid(continent.mundo):
		return false

	if continent.map_baking or continent.mundo.map_baking:
		return false

	if not _acquire_bake_lock():
		return false

	baking = true

	previous_stream = World.stream

	World.stream = false

	continent.map_baking = true
	continent.mundo.map_baking = true

	return true


func _exit_tree() -> void:
	if baking or owns_bake_lock:
		end_bake()



func end_bake() -> void:
	if baking:
		_clear_snapshot()

		World.stream = previous_stream

		if is_instance_valid(continent):
			continent.map_baking = false

			if is_instance_valid(continent.mundo):
				continent.mundo.map_baking = false

		baking = false

	_release_bake_lock()


func bake_test(x: int, z: int) -> void:

	if not begin_bake():
		return

	print("Map Baker: captura de prueba.")

	var result := await capture_tile(x, z, true)

	end_bake()

	if result == OK:

		print(
			"Captura guardada: ",
			ProjectSettings.globalize_path("user://map_baker/pruebas/".path_join(tile_path(x, z).get_file()))
		)

	else:
		push_error(
			"Error de captura: %s" % result
		)


func bake_all(skip_existing := true) -> Error:
	if not begin_bake():
		return ERR_BUSY

	var total := TILE_COUNT * TILE_COUNT
	var completed := 0
	var captured := 0
	var skipped := 0

	for z in range(TILE_COUNT):
		for x in range(TILE_COUNT):
			if skip_existing and _valid_tile(tile_path(x, z)):
				skipped += 1
			else:
				var result := await capture_tile(x, z)

				if result != OK:
					end_bake()
					push_error(
						"Map Baker: error en mosaico %d,%d: %s"
						% [x, z, result]
					)
					return result

				captured += 1

			completed += 1

			print(
				"Map Baker: %d/%d (%.1f%%)"
				% [completed, total, 100.0 * completed / total]
			)

			await get_tree().process_frame

	end_bake()

	print("MAP BAKER: GENERACION COMPLETADA")
	print("Mosaicos capturados: ", captured)
	print("Mosaicos conservados: ", skipped)

	return OK



func tiles_for_area(area: Rect2) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []

	if not area.position.is_finite() or not area.size.is_finite():
		return tiles

	if area.size.x <= 0.0 or area.size.y <= 0.0:
		return tiles

	for z in range(TILE_COUNT):
		for x in range(TILE_COUNT):
			if tile_area(x, z).intersects(area):
				tiles.append(Vector2i(x, z))

	return tiles


func bake_area(area: Rect2) -> Error:
	var tiles := tiles_for_area(area)

	if tiles.is_empty():
		push_error("Map Baker: area invalida o fuera del continente.")
		return ERR_INVALID_PARAMETER

	if not begin_bake():
		return ERR_BUSY

	var completed := 0
	var total := tiles.size()

	print("Map Baker: regeneracion parcial.")
	print("Area: ", area)
	print("Mosaicos afectados: ", total)

	for tile in tiles:
		print("Regenerando mosaico: ", tile)

		var result := await capture_tile(tile.x, tile.y)

		if result != OK:
			end_bake()
			push_error(
				"Error al regenerar mosaico %s: %s" % [
					tile,
					result
				]
			)
			return result

		completed += 1

		print(
			"Map Baker: %d/%d (%.1f%%)" % [
				completed,
				total,
				100.0 * completed / total
			]
		)

		await get_tree().process_frame

	end_bake()

	print("MAP BAKER: ZONA REGENERADA")

	return OK


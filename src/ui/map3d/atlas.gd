extends SubViewportContainer
## Proyección ortográfica en metros. El pivote de la cámara sigue el terreno.
const LAND := Rect2(-4096, -3328, 8192, 8192)
const TILE := 512
const STEPS := [64, 32, 16, 8, 4]
var world_data: MundoData
var view := SubViewport.new()
var camera := Camera3D.new()
var ground := ShaderMaterial.new()
var patches: Dictionary[Vector2i, MeshInstance3D] = {}
var grids: Dictionary[int, ArrayMesh] = {}
var pivot := Vector2.ZERO
var ppm := 1.0
var yaw := 0.0
var pitch := deg_to_rad(55.0)
var exaggeration := 1.5
var step := 0
var height_tex: ImageTexture
var sky: TerrainData
var area := LAND
var survey: Texture2D
var revealed := false
const Scenery = preload("res://src/ui/map3d/scenery.gd")
var scenery: Scenery


func populate(origins: Dictionary, roads: Array, known: Callable) -> void:
	scenery = Scenery.new()
	view.add_child(scenery)
	scenery.configure(world_data, origins, roads, known)
	set_survey(survey, revealed)



func set_survey(mask: Texture2D, show_all: bool) -> void:
	survey = mask
	revealed = show_all
	ground.set_shader_parameter("survey", mask)
	ground.set_shader_parameter("show_all", show_all)
	if scenery:
		scenery.detail.set_shader_parameter("survey", mask)
		scenery.detail.set_shader_parameter("show_all", show_all)
		scenery.last = Vector3.INF
		if size.x > 0:
			scenery.update_view(pivot,size.length()/ppm,sky != null)


func set_sky(data: TerrainData, bounds: Rect2) -> void:
	sky = data
	area = bounds
	var image := Image.create_from_data(data.size, data.size, false, Image.FORMAT_RF, data.heights.to_byte_array())
	ground.set_shader_parameter("sky_height", ImageTexture.create_from_image(image))
	ground.set_shader_parameter("sky_layer", true)
	ground.set_shader_parameter("bounds", Vector4(area.position.x,area.position.y,area.size.x,area.size.y))


func setup(data: MundoData, satellite: Texture2D) -> void:
	world_data = data
	mouse_filter = MOUSE_FILTER_IGNORE
	show_behind_parent = true
	stretch = true
	view.world_3d = World3D.new()
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	view.transparent_bg = true
	view.physics_object_picking = false
	add_child(view)
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 1.0
	camera.far = 40000.0
	camera.current = true
	ground.shader = preload("res://assets/shaders/atlas.gdshader")
	height_tex = ImageTexture.create_from_image(Image.create_from_data(2048, 2048, false, Image.FORMAT_RG8, data.alto))
	ground.set_shader_parameter("heights", height_tex)
	ground.set_shader_parameter("satellite", satellite)
	if data.agua.size() == 1025 * 1025 * 2:
		var levels := Image.create_from_data(1025,1025,false,Image.FORMAT_RG8,data.agua)
		ground.set_shader_parameter("levels", ImageTexture.create_from_image(levels))
		ground.set_shader_parameter("wet", true)


static func grid(spacing: int) -> ArrayMesh:
	var n := TILE / spacing
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	for z in n + 1:
		for x in n + 1:
			verts.append(Vector3(x * spacing, 0, z * spacing))
			if x < n and z < n:
				var i := z * (n + 1) + x
				var j := i + n + 1
				indices.append_array(PackedInt32Array([i, i+1, j, j, i+1, j+1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	result.custom_aabb = AABB(Vector3(0,-200,0), Vector3(TILE,1800,TILE))
	return result


func height(p: Vector2) -> float:
	if sky:
		var local := p - area.get_center()
		return sky.height_at(local.x, local.y) * exaggeration
	var h := world_data.alto_en(p.x, p.y)
	if not world_data.agua.is_empty():
		h = maxf(h, world_data.agua_en(p.x, p.y))
	return h * exaggeration


func pan(delta: Vector2) -> Vector2:
	return Vector2(delta.x, delta.y / sin(pitch)).rotated(-yaw) / ppm


func project(p: Vector2) -> Vector2:
	var d := (p - pivot).rotated(yaw)
	d.y = d.y * sin(pitch) - (height(p) - height(pivot)) * cos(pitch)
	return size * 0.5 + d * ppm


func pick(pixel: Vector2) -> Vector2:
	var base := pivot + pan(pixel - size * 0.5)
	var direction := Vector2.DOWN.rotated(-yaw) / tan(pitch)
	var y := height(pivot)
	# Recorrer desde el lado de la cámara y refinar el primer cruce.
	var high := 1300.0
	for i in range(1, 377):
		var low := high - 4.0
		var p := base + direction * (low - y)
		if height(p) >= low:
			for k in 12:
				var mid := (low + high) * 0.5
				if height(base + direction * (mid - y)) > mid:
					low = mid
				else:
					high = mid
			return base + direction * ((high + low) * 0.5 - y)
		high = low
	return base


func sync(at: Vector2, scale_px: float) -> void:
	if size.x <= 0 or size.y <= 0 or scale_px <= 0:
		return
	pivot = at
	ppm = scale_px
	camera.size = size.y / ppm
	camera.rotation = Vector3(-pitch, yaw, 0)
	camera.position = Vector3(at.x, height(at), at.y) + camera.basis.z * 18000
	ground.set_shader_parameter("vertical", exaggeration)
	var extent := size.length() * 0.5 / ppm
	var radius := extent / sin(pitch) + 420.0 / tan(pitch)
	var first := Vector2i(((at - LAND.position - Vector2.ONE * radius) / TILE).floor()).clampi(0, 16)
	var end := Vector2i(((at - LAND.position + Vector2.ONE * radius) / TILE).ceil()).clampi(0, 16)
	if sky:
		first = first.max(Vector2i(((area.position - LAND.position) / TILE).floor()))
		end = end.min(Vector2i(((area.end - LAND.position) / TILE).ceil())).max(first)
	var rect := Rect2i(first, end - first)
	for key: Vector2i in patches.keys():
		if not rect.has_point(key):
			patches[key].queue_free()
			patches.erase(key)
	# La misma separación a ambos lados de cada unión evita grietas.
	var next := 4
	while next < 64 and rect.get_area() * 2 * (512 / next) ** 2 > 500000:
		next *= 2
	if not grids.has(next):
		grids[next] = grid(next)
	for z in range(first.y, end.y):
		for x in range(first.x, end.x):
			var key := Vector2i(x,z)
			if not patches.has(key):
				var node := MeshInstance3D.new()
				node.position = Vector3(-4096 + x * TILE, 0, -3328 + z * TILE)
				node.material_override = ground
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				view.add_child(node)
				patches[key] = node
			if patches[key].mesh != grids[next]:
				patches[key].mesh = grids[next]
	step = next
	if scenery:
		scenery.detail.set_shader_parameter("vertical",exaggeration)
		scenery.update_view(pivot,size.length()/ppm,sky != null)

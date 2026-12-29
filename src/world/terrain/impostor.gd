class_name TreeImpostor
extends Node
## Atlas de 8 vistas por especie, dibujado en la placa del jugador la primera vez que se carga y guardado
## en user://. Una especie por vez; hasta que está, Vegetation sigue con la malla lejana.

const VERSION := 1 ## subir si cambia el horneado
const VIEWS := 8
const TILE := 256
const DIR := "user://impostores/"
const GROUP := &"vegetacion"
const SHADER := preload("res://assets/shaders/impostor.gdshader")
## Solo albedo y recorte: sin luces, clima ni tinte de región (eso lo pone impostor.gdshader al dibujar).
const BAKE := "shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tinte : source_color = vec3(1.0);
uniform float hoja = 0.0;
uniform float centro_y = 3.5;
uniform float uv_escala = 1.0;
varying float interior;
void vertex() { interior = smoothstep(0.0, 2.2, length(VERTEX - vec3(0.0, centro_y, 0.0))); }
void fragment() {
	vec4 t = texture(tex, UV * uv_escala);
	if (hoja > 0.5) {
		ALPHA = t.a;
		ALPHA_SCISSOR_THRESHOLD = 0.45;
	}
	ALBEDO = t.rgb * tinte * (hoja > 0.5 ? mix(0.8, 1.35, interior) : mix(0.75, 1.0, COLOR.r));
}"

static var _done: Dictionary = {} ## especie -> ArrayMesh, o null si no salió
static var _queue: Dictionary = {} ## especie -> malla de origen
static var _baker: TreeImpostor

static func supported() -> bool:
	return RenderingServer.get_rendering_device() != null

static func mesh_of(species: String) -> ArrayMesh:
	return _done.get(species)

static func request(species: String, source: Mesh) -> void:
	if _done.has(species) or _queue.has(species) or not supported():
		return
	_queue[species] = source
	if not is_instance_valid(_baker):
		_baker = TreeImpostor.new()
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_baker)

## Medidas y colores que comparten el horneado y el shader.
static func info(source: Mesh) -> Dictionary:
	var box := source.get_aabb()
	var radius := 0.0
	var leaf: ShaderMaterial = null
	for i in source.get_surface_count():
		for v: Vector3 in source.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			radius = maxf(radius, Vector2(v.x, v.z).length())
		var m := source.surface_get_material(i) as ShaderMaterial
		if leaf == null and _is_leaf(m):
			leaf = m
	var side := maxf(radius * 2.0, box.size.y) * 1.06
	return {"side": side, "base": box.position.y - side * 0.02, "centro": _param(leaf, &"centro_y", 3.5),
		"hoja": 1.0 if leaf else 0.0, "translucidez": _param(leaf, &"translucidez", Color.BLACK), "caduca": _param(leaf, &"caduca", 0.0) if leaf else 0.0}

static func _is_leaf(m: ShaderMaterial) -> bool:
	return m != null and m.shader.resource_path.ends_with("follaje.gdshader")

static func _param(m: ShaderMaterial, key: StringName, fallback: Variant) -> Variant:
	var v: Variant = m.get_shader_parameter(key) if m else null
	return fallback if v == null else v

## Material de horneado de una superficie: misma textura y mismo tinte que la malla cercana.
static func bake_material(source: Material) -> ShaderMaterial:
	var m := source as ShaderMaterial
	var out := EnemyFx.material(BAKE)
	var base := source as BaseMaterial3D
	out.set_shader_parameter(&"tex", base.albedo_texture if base else _param(m, &"albedo_tex", null))
	out.set_shader_parameter(&"tinte", base.albedo_color if base else _param(m, &"tinte", Color.WHITE))
	out.set_shader_parameter(&"hoja", 1.0 if _is_leaf(m) else 0.0)
	out.set_shader_parameter(&"centro_y", _param(m, &"centro_y", 3.5))
	out.set_shader_parameter(&"uv_escala", _param(m, &"uv_escala", 1.0))
	return out

## Cambia si cambia la malla, su textura o VERSION.
static func key(source: Mesh) -> int:
	var parts: Array = [VERSION, TILE]
	for i in source.get_surface_count():
		var arrays := source.surface_get_arrays(i)
		var bake := bake_material(source.surface_get_material(i))
		var tex := bake.get_shader_parameter(&"tex") as Texture2D
		parts.append_array([arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_TEX_UV], tex.resource_path if tex else "",
			bake.get_shader_parameter(&"tinte")])
	return hash(parts)

## Promedio lineal de lo que se ve (alfa sobre el recorte).
static func mean_albedo(img: Image) -> Color:
	var sum := Color(0, 0, 0, 0)
	var n := 0
	for y in range(0, img.get_height(), 4):
		for x in range(0, img.get_width(), 4):
			var c := img.get_pixel(x, y)
			if c.a > 0.45:
				sum += c.srgb_to_linear()
				n += 1
	return Color(sum.r / n, sum.g / n, sum.b / n) if n else Color(0, 0, 0, 0)

## Arma el cartel de una especie a partir de su atlas.
static func register(species: String, atlas: Texture2D, data: Dictionary) -> ArrayMesh:
	var side: float = data.side
	var base: float = data.base
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-side / 2, base, 0), Vector3(-side / 2, base + side, 0),
		Vector3(side / 2, base + side, 0), Vector3(side / 2, base, 0)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.custom_aabb = AABB(Vector3(-side / 2, base, -side / 2), Vector3.ONE * side)
	var m := ShaderMaterial.new()
	m.shader = SHADER
	for p: Array in [[&"atlas", atlas], [&"lado", side], [&"base_y", base], [&"centro_y", data.centro],
			[&"hoja", data.hoja], [&"translucidez", data.translucidez], [&"caduca", data.get("caduca", 0.0)]]:
		m.set_shader_parameter(p[0], p[1])
	mesh.surface_set_material(0, m)
	_done[species] = mesh
	return mesh

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	while not _queue.is_empty():
		var species: String = _queue.keys()[0]
		var source: Mesh = _queue[species]
		var path := "%s%s_%x.png" % [DIR, species, key(source)]
		var data := info(source)
		var img: Image = Image.load_from_file(path) if FileAccess.file_exists(path) else null
		if img == null:
			img = await _bake(source, data)
			# Un atlas vacío dejaría el árbol invisible: mejor seguir con la malla.
			if img != null and mean_albedo(img).a > 0.0:
				DirAccess.make_dir_recursive_absolute(DIR)
				img.save_png(path)
				print("impostor %s: albedo medio del atlas %s" % [species, mean_albedo(img)])
			else:
				img = null
		_queue.erase(species)
		if img == null:
			_done[species] = null
		else:
			img.fix_alpha_edges()
			img.generate_mipmaps()
			register(species, ImageTexture.create_from_image(img), data)
			get_tree().call_group(GROUP, &"apply_impostor", species)
		await get_tree().process_frame
	_baker = null
	queue_free()

## Las 8 vistas en una sola pasada: 8 copias giradas, en grilla, frente a una cámara ortográfica.
func _bake(source: Mesh, data: Dictionary) -> Image:
	var side: float = data.side
	var viewport := SubViewport.new()
	viewport.size = Vector2i(TILE * 4, TILE * 2)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = side * 2.0
	camera.position.z = 200.0 # lejos: también apaga cualquier efecto por cercanía
	camera.far = 400.0
	camera.environment = Environment.new()
	viewport.add_child(camera)
	var finish: Array[ShaderMaterial] = []
	for i in source.get_surface_count():
		finish.append(bake_material(source.surface_get_material(i)))
	for k in VIEWS:
		var copy := MeshInstance3D.new()
		copy.mesh = source
		for i in finish.size():
			copy.set_surface_override_material(i, finish[i])
		copy.basis = Basis(Vector3.UP, -TAU * k / VIEWS)
		copy.position = Vector3((k % 4 - 1.5) * side, (0.5 - floorf(k / 4.0)) * side - (float(data.base) + side * 0.5), 0.0)
		viewport.add_child(copy)
	add_child(viewport)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := viewport.get_texture().get_image()
	viewport.queue_free()
	if img != null:
		img.convert(Image.FORMAT_RGBA8)
	return img

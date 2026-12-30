extends RefCounted
## Props chicos con varios materiales -> una sola superficie con un material compartido (arreglo de texturas):
## un dibujo por lote en vez de uno por material. Lo que brilla (llamas, cristales) queda como estaba.

const PROP_MAX := 2.5 ## metros del lado más largo
const SIDE := 512
const SHADER := "res://src/world/lod/atlas.gdshader"
const LAYERS: Array[String] = ["madera_tabla", "madera_viga", "corteza", "hierro", "bronce", "paja", "tela", "cuero",
	"hueso", "cera", "piedra_tallada", "ladrillo_oscuro"]

static var _made: Dictionary = {} ## Mesh -> Mesh
static var _material: ShaderMaterial
static var _failed := false


## La malla unida, o la misma si no conviene.
static func merged(mesh: Mesh) -> Mesh:
	if not _made.has(mesh):
		_made[mesh] = _merge(mesh)
	return _made[mesh]


static func _layer(mesh: Mesh, i: int) -> int:
	var m := mesh.surface_get_material(i) as ShaderMaterial
	if m == null or m.shader == null or not m.shader.resource_path.ends_with("/entorno.gdshader"):
		return -1
	var glow: Variant = m.get_shader_parameter(&"emision_energia")
	if glow != null and float(glow) > 0.0:
		return -1
	return LAYERS.find(m.resource_name)


static func _merge(mesh: Mesh) -> Mesh:
	var am := mesh as ArrayMesh
	var box := mesh.get_aabb().size
	if am == null or am.get_blend_shape_count() > 0 or maxf(box.x, maxf(box.y, box.z)) > PROP_MAX:
		return mesh
	var take: Array[int] = []
	var rest: Array[int] = []
	for i in mesh.get_surface_count():
		if am.surface_get_primitive_type(i) == Mesh.PRIMITIVE_TRIANGLES and _layer(mesh, i) >= 0:
			take.append(i)
		else:
			rest.append(i)
	if take.size() < 2 or material() == null:
		return mesh
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var layers := PackedVector2Array()
	var index := PackedInt32Array()
	for i in take:
		var a := mesh.surface_get_arrays(i)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n := v.size()
		var base := verts.size()
		verts.append_array(v)
		normals.append_array(a[Mesh.ARRAY_NORMAL])
		if a[Mesh.ARRAY_TANGENT] != null:
			tangents.append_array(a[Mesh.ARRAY_TANGENT])
		else:
			for k in n:
				tangents.append_array(PackedFloat32Array([1, 0, 0, 1]))
		if a[Mesh.ARRAY_COLOR] != null:
			colors.append_array(a[Mesh.ARRAY_COLOR])
		else:
			var white := PackedColorArray()
			white.resize(n)
			white.fill(Color.WHITE)
			colors.append_array(white)
		var uv := PackedVector2Array()
		if a[Mesh.ARRAY_TEX_UV] != null:
			uv = a[Mesh.ARRAY_TEX_UV]
		uv.resize(n)
		uvs.append_array(uv)
		var layer := PackedVector2Array()
		layer.resize(n)
		layer.fill(Vector2(_layer(mesh, i), 0))
		layers.append_array(layer)
		if a[Mesh.ARRAY_INDEX] == null or (a[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			for k in n:
				index.append(base + k)
		else:
			for k: int in a[Mesh.ARRAY_INDEX]:
				index.append(base + k)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = layers
	arrays[Mesh.ARRAY_INDEX] = index
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	out.surface_set_material(0, _material)
	for i in rest:
		out.add_surface_from_arrays(am.surface_get_primitive_type(i), mesh.surface_get_arrays(i), [], {}, am.surface_get_format(i) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		out.surface_set_material(out.get_surface_count() - 1, mesh.surface_get_material(i))
	return out


## El material compartido. null si las texturas no se pueden leer (se deja todo como estaba).
static func material() -> ShaderMaterial:
	if _material != null or _failed:
		return _material
	var arrays: Array[Texture2DArray] = []
	for kind: String in ["albedo", "normal", "orm"]:
		var images: Array[Image] = []
		for set_name in LAYERS:
			var path := MaterialLibrary.PBR % [set_name, kind]
			var tex := load(path) as Texture2D if ResourceLoader.exists(path) else null
			var img := _sized(tex.get_image() if tex else null)
			if img == null:
				_failed = true
				return null
			images.append(img)
		if images.any(func(i: Image) -> bool: return i.get_format() != images[0].get_format() or i.has_mipmaps() != images[0].has_mipmaps()):
			for img in images:
				if img.is_compressed():
					img.decompress()
				img.convert(Image.FORMAT_RGBA8)
				img.generate_mipmaps(kind == "normal")
		var array := Texture2DArray.new()
		if array.create_from_images(images) != OK:
			_failed = true
			return null
		arrays.append(array)
	_material = ShaderMaterial.new()
	_material.shader = load(SHADER)
	_material.set_shader_parameter(&"albedo_tex", arrays[0])
	_material.set_shader_parameter(&"normal_tex", arrays[1])
	_material.set_shader_parameter(&"orm_tex", arrays[2])
	var shape := PackedVector4Array()
	var weather := PackedVector4Array()
	var rust := PackedVector4Array()
	var f0 := PackedVector4Array()
	var mean := PackedVector4Array()
	for set_name in LAYERS:
		var m := MaterialLibrary.get_material(set_name) as ShaderMaterial
		var p := func(key: StringName, fallback: float) -> float:
			var v: Variant = m.get_shader_parameter(key)
			return fallback if v == null else float(v)
		shape.append(Vector4(p.call(&"uv_escala", 1.0), p.call(&"rugosidad", 1.0), p.call(&"metal", 0.0), p.call(&"normal_fuerza", 1.0)))
		weather.append(Vector4(p.call(&"variacion", 1.0), p.call(&"acumula", 1.0), p.call(&"mojable", 1.0), p.call(&"desgaste", 1.0)))
		var patina: Variant = m.get_shader_parameter(&"patina")
		var c := (patina as Color).srgb_to_linear() if patina != null else Color.BLACK
		rust.append(Vector4(c.r, c.g, c.b, p.call(&"acabado", 0.0)))
		var metal: Vector3 = MaterialLibrary.METAL_F0.get(set_name, Vector3.ZERO)
		f0.append(Vector4(metal.x, metal.y, metal.z, p.call(&"fibra", 0.0)))
		var tone: Vector3 = MaterialLibrary.METAL_MEDIO.get(set_name, Vector3.ONE)
		mean.append(Vector4(tone.x, tone.y, tone.z, p.call(&"detalle", 0.7)))
	_material.set_shader_parameter(&"forma", shape)
	_material.set_shader_parameter(&"clima_capa", weather)
	_material.set_shader_parameter(&"patina_capa", rust)
	_material.set_shader_parameter(&"f0_capa", f0)
	_material.set_shader_parameter(&"medio_capa", mean)
	return _material


## A SIDE×SIDE reusando los mipmaps que ya trae (sin recomprimir).
static func _sized(img: Image) -> Image:
	if img == null or img.is_empty():
		return null
	img = img.duplicate() # sin placa get_image devuelve la imagen guardada
	var w := img.get_width()
	if w == SIDE and img.get_height() == SIDE:
		return img
	var level := int(log(float(w) / SIDE) / log(2.0))
	if w > SIDE and img.has_mipmaps() and SIDE << level == w and img.get_height() == w:
		return Image.create_from_data(SIDE, SIDE, true, img.get_format(), img.get_data().slice(img.get_mipmap_offset(level)))
	if img.is_compressed():
		img.decompress()
	img.resize(SIDE, SIDE)
	img.generate_mipmaps()
	return img

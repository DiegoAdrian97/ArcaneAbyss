class_name MaterialLibrary
## Shared materials by name. `apply()` swaps the empty GLB materials for these.

const PBR := "res://assets/textures/pbr/%s_%s.png"
const NAT := "res://assets/textures/nat/%s_albedo.png"
const SHADERS := "res://assets/shaders/%s.gdshader"

## Placeholder colour (02_arte palette) used when a PBR set is missing: also the list of known sets.
const SETS: Dictionary = {
	"piedra_tallada": "5b5a58", "piedra_sillar": "6f6a63", "piedra_rustica": "55524e", "losa": "4f4d4b",
	"adoquin": "55514c", "roca": "45474a", "madera_tabla": "6a5440", "madera_viga": "4a3a2c",
	"corteza": "41342a", "corteza_muerta": "55504a", "teja": "5a3b33", "paja": "8a7444", "revoque": "8d8371",
	"hierro": "3d4046", "bronce": "7a5c34", "oro": "b08a3a", "cuero": "4a3526", "tela": "55343a",
	"hueso": "b8ab8e", "cera": "c9b98f", "obsidiana": "1c1a22", "marmol_aguja": "8b8a90", "hielo": "8fb4c8",
	"cristal": "6a3a78", "ladrillo_oscuro": "3f322f",
	"membrana": "4a2436", "colmillo": "c9bda0", "pelaje": "5a4636", "plumas": "55514c",
	"piel_bicho": "4c4a3a", "piedra_partida": "5e5a55", "molduras": "5a5048", # molduras: trim sheet de ocho tiras
}
## Color real de cada metal (F0 lineal) y promedio lineal de su textura (para conservar las manchas).
const METAL_F0 := {"hierro": Vector3(0.50, 0.49, 0.47), "bronce": Vector3(0.80, 0.55, 0.30), "oro": Vector3(1.0, 0.77, 0.34)}
const METAL_MEDIO := {"hierro": Vector3(0.070, 0.075, 0.089), "bronce": Vector3(0.219, 0.123, 0.040), "oro": Vector3(0.295, 0.167, 0.033)}
## Juegos con parallax en alto y ultra (metros de hondo).
const RELIEVE := {"adoquin": 0.035, "losa": 0.02, "piedra_rustica": 0.04, "piedra_sillar": 0.025, "teja": 0.03}
## Nombres de superficie de los GLB que son otro material con otro nombre.
const ALIAS := {"marmol": "marmol_aguja", "emisivo_arcano": "runa"}
## Coloured slates: each quarter of the city has its own roofs.
const SLATES := {"pizarra_azul": Color(0.42, 0.62, 1.05), "pizarra_vino": Color(0.92, 0.42, 0.38), "pizarra_verde": Color(0.42, 0.62, 0.5), "pizarra_violeta": Color(0.72, 0.5, 1.0)}
const TERRAIN_LAYERS: Array[String] = ["suelo_bosque", "pasto_tierra", "sendero", "barro", "ceniza", "roca",
	"grava", "adoquin", "nieve", "hielo_suelo", "roca_helada", "musgo", "roca_volcanica", "suelo_fungico",
	"arena_cristal", "losa_rota"]
const TERRAIN_COLORS: Array[String] = ["35331f", "4b4a2a", "5a4732", "33291f", "5d5955", "4d4c4b", "605a52",
	"55514c", "b4bfcd", "7fa6bd", "67727c", "3d4826", "2b2321", "2f3a3d", "6a5a7a", "4a4846"]
const METALS: Array[String] = ["hierro", "bronce", "oro"]
const SMALL_PROPS: Array[String] = ["barril", "caja", "costal", "lena", "carro", "heno", "mesa", "silla", "olla",
	"herramientas", "escalera_mano", "rueda", "velas", "cerca", "yunque", "Tendedero", "Farol"]
## Foliage card materials: name -> [leaf colour, translucency, wind]
const FOLIAGE: Dictionary = {
	"hojas": ["46512c", "7d8c33", 1.0], "hojas_oscuras": ["313d27", "52682e", 1.0],
	"hojas_pantano": ["43492f", "6f7a3a", 1.0], "agujas": ["2c3c30", "49603a", 0.6],
	"agujas_nevadas": ["55675f", "6d8a80", 0.5], "helecho": ["3c5229", "79993a", 0.9],
	"arbusto": ["3f4a2a", "6d8230", 0.8], "flor": ["8a6f8c", "b07ab0", 0.9], "junco": ["5b5a32", "8c8a40", 1.2],
	"hojas_otono": ["8a4522", "c8642a", 1.0], "hojas_doradas": ["a87c2a", "d8a83a", 1.1], "hojas_sauce": ["6d7a3e", "9aa850", 1.2],
	"hojas_flor": ["b87a8c", "e0a0b0", 1.0], "campo": ["8a7a3a", "b89a48", 1.1],
	"hojas_abedul": ["6e7c3a", "a2ac4c", 1.3], "hojas_haya": ["42572c", "78903a", 0.9], "hojas_arce": ["7a2a20", "c8482c", 1.0],
	"agujas_doradas": ["8a6c2c", "b8923c", 0.6],
	"nenufar": ["35452b", "5c7a34", 0.1], "enredadera": ["38482a", "66803a", 0.3],
}
const ELEMENT_COLORS: Dictionary = {
	"fuego": "ff7a1a", "hielo": "4fe3ff", "electricidad": "a56bff", "oscuridad": "6a1fb0",
	"arcano": "ff2fb3", "gravedad": "3a3cff",
}

## Otra piedra u otra corteza con la misma textura: nombre -> [juego, tinte].
const TINTADOS: Dictionary = {
	"corteza_abedul": ["corteza_muerta", Color(1.66, 1.64, 1.6)], "corteza_lisa": ["corteza_muerta", Color(1.1, 1.08, 1.04)],
	"coral": ["roca", Color(2.3, 0.95, 0.85)],
	"roca_pantano": ["roca", Color(0.74, 0.78, 0.66)],
}

static var _cache: Dictionary = {}
static var _rough: Dictionary = {}
static var _noise: ImageTexture
static var _waves: ImageTexture
static var _terrain: Array[TextureLayered] = []


## Binds the global noise sampler. Safe to call often.
static func init_globals() -> void:
	if _noise == null:
		_noise = _make_noise_rgba()
		RenderingServer.global_shader_parameter_set(&"g_ruido", _noise)


static func get_material(name: StringName) -> Material:
	init_globals()
	if _cache.has(name):
		return _cache[name]
	var m := _build(String(name))
	if m != null and not ALIAS.has(String(name)):
		m.resource_name = name
	_cache[name] = m
	return m


## Replaces every surface whose material (or surface) name is known. Unknown names are left alone.
## `techo`: a slate of another colour for the roofs of one building (meta "techo" on its node).
static func apply(root: Node, techo: StringName = &"") -> void:
	apply_some([[root, techo]], INF)


## Lo mismo por turnos: `left` es [[nodo, techo]...] y se vacía hasta llegar a `until` (Time.get_ticks_usec).
static func apply_some(left: Array, until: float) -> void:
	while not left.is_empty():
		var next: Array = left.pop_back()
		if is_instance_valid(next[0]) and not next[0] is Vegetation: # sus mallas ya vienen con material
			var techo := _dress(next[0], next[1])
			var children := (next[0] as Node).get_children()
			children.reverse()
			for child in children:
				left.append([child, techo])
		if Time.get_ticks_usec() > until:
			return


static func _dress(root: Node, techo: StringName) -> StringName:
	if techo == &"":
		var up := root
		for i in 3:
			if up == null:
				break
			if up.has_meta(&"techo"):
				techo = up.get_meta(&"techo")
				break
			up = up.get_parent()
	# Clutter stops being drawn (and casting) past a few dozen metres; fences and laundry too.
	if root is Node3D and String(root.name).rstrip("0123456789_") in SMALL_PROPS:
		_cull_far(root, 55.0)
	var mi := root as MeshInstance3D
	if mi != null and mi.mesh != null:
		for i in mi.mesh.get_surface_count():
			var set_name := _surface_name(mi.mesh, i)
			var roof := techo != &"" and set_name == &"hierro"
			var shared := get_material(techo if roof else set_name)
			# Solo dos alturas de alero. Compartirlas evita reservar datos de instancia
			# para cada roca, pared y tablón que usa el shader del entorno.
			if roof and shared is ShaderMaterial and (String(mi.name).begins_with("edificio_b") or String(mi.name).begins_with("edificio_d") or String(mi.name).begins_with("Pareada")):
				var key := "alto/" + String(techo)
				if not _cache.has(key):
					var high := shared.duplicate() as ShaderMaterial
					high.set_shader_parameter(&"alero", 13.3)
					_cache[key] = high
				shared = _cache[key]
			if shared != null:
				mi.set_surface_override_material(i, shared)
				if set_name in ReflejoPlano.WATERS and mi.mesh.get_surface_count() == 1:
					ReflejoPlano.mark(mi)
	var mmi := root as MultiMeshInstance3D
	if mmi != null and mmi.multimesh != null and mmi.multimesh.mesh != null:
		apply_mesh(mmi.multimesh.mesh)
	return techo


static func apply_mesh(mesh: Mesh) -> void:
	for i in mesh.get_surface_count():
		var shared := get_material(_surface_name(mesh, i))
		if shared != null:
			mesh.surface_set_material(i, shared)


static func _cull_far(node: Node, distance: float) -> void:
	var g := node as GeometryInstance3D
	if g != null:
		g.visibility_range_end = distance
	for c in node.get_children():
		_cull_far(c, distance)


static func _surface_name(mesh: Mesh, i: int) -> StringName:
	var m := mesh.surface_get_material(i)
	if m != null and m.resource_name != "":
		return StringName(m.resource_name)
	var am := mesh as ArrayMesh
	return StringName(am.surface_get_name(i)) if am != null else &""


## Da relieve y rugosidad variable a un material armado en código, sin tocar su color.
## `triplanar`: para primitivas estiradas, donde la UV no sirve.
static func relieve(m: BaseMaterial3D, set_name: String, triplanar := false) -> BaseMaterial3D:
	m.normal_enabled = true
	m.normal_texture = _pbr(set_name, "normal")
	var orm := _pbr(set_name, "orm")
	m.roughness_texture = orm
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	if m.ao_texture == null:
		m.ao_enabled = true
		m.ao_texture = orm
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if set_name in METALS and m.metallic_texture == null:
		m.metallic_texture = orm
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.roughness = clampf(m.roughness / _mean_rough(set_name, orm), 0.04, 1.0)
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 2.0
	return m


static func _mean_rough(set_name: String, orm: Texture2D) -> float:
	if not _rough.has(set_name):
		var img := orm.get_image()
		if img == null or img.is_empty(): # sin servidor de dibujo (headless)
			return 0.7
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.resize(1, 1, Image.INTERPOLATE_BILINEAR)
		_rough[set_name] = maxf(img.get_pixel(0, 0).g, 0.05)
	return _rough[set_name]


static func _build(n: String) -> Material:
	if ALIAS.has(n):
		return get_material(StringName(String(ALIAS[n])))
	if n == "telarana":
		var web := StandardMaterial3D.new()
		web.cull_mode = BaseMaterial3D.CULL_DISABLED
		web.roughness = 0.9
		return relieve(web, "tela")
	if TINTADOS.has(n):
		var dyed := _surface(TINTADOS[n][0])
		dyed.set_shader_parameter(&"tinte", TINTADOS[n][1])
		return dyed
	if SETS.has(n) and n != "cristal" and n != "hielo":
		return _surface(n)
	if FOLIAGE.has(n):
		return _foliage(n)
	if SLATES.has(n):
		var slate := _surface("hierro")
		slate.set_shader_parameter(&"pizarra", SLATES[n])
		# Techos de las Agujas: pizarra lisa que refleja el cielo frío, como metal.
		slate.set_shader_parameter(&"rugosidad", 0.55)
		slate.set_shader_parameter(&"teja_brillo", 0.45)
		for channel: String in ["albedo", "normal", "orm"]:
			slate.set_shader_parameter("teja_" + channel, _pbr("teja", channel))
		return slate
	if n.begins_with("cristal"):
		var el := n.trim_prefix("cristal_")
		return _crystal(Color(String(ELEMENT_COLORS.get(el, "ff2fb3"))), 1.6)
	if n in TERRAIN_LAYERS: # un túmulo es del mismo pasto que el suelo
		return _surface(n)
	match n:
		"vidrio_luz":
			var g := _crystal(Color("ffae52"), 3.0)
			g.set_shader_parameter(&"ventana", true)
			g.set_shader_parameter(&"facetas", 0.15)
			g.set_shader_parameter(&"pulso", 0.05)
			return g
		"hielo":
			var h := _crystal(Color("4fe3ff"), 0.55)
			h.set_shader_parameter(&"cuerpo", Color(0.16, 0.30, 0.40))
			h.set_shader_parameter(&"pulso", 0.0)
			return h
		"runa":
			return _glow("cristal", Color("ff2fb3"), 4.0)
		"veta":
			return shader_material("grieta")
		"brasa":
			return _glow("roca", Color("ff5a0a"), 3.0)
		"vela", "llama", "emisivo_fuego": # el último es el nombre con que salen los conos y brasas de los GLB
			return shader_material("llama")
		"hongo":
			var f := _glow("cera", Color("35d6b0"), 2.4)
			f.set_shader_parameter(&"tinte", Color(0.35, 0.55, 0.55))
			return f
		"lava":
			return shader_material("lava")
		"pasto":
			return shader_material("pasto")
		"agua", "agua_rio", "agua_pantano", "agua_hielo", "agua_biomas":
			return water(StringName(n))
	return null


static func shader_material(shader: String) -> ShaderMaterial:
	init_globals()
	var m := ShaderMaterial.new()
	m.shader = load(SHADERS % shader)
	if shader == "pasto":
		m.set_shader_parameter(&"detalle_tex", load("res://assets/textures/nat/pasto_detalle.png"))
	elif shader == "cristal" or shader == "lava":
		var solid := "cristal" if shader == "cristal" else "roca_volcanica"
		m.set_shader_parameter(&"normal_tex", _pbr(solid, "normal"))
		m.set_shader_parameter(&"orm_tex", _pbr(solid, "orm"))
	elif shader == "bicho" or shader == "ave":
		var coat := "pelaje" if shader == "bicho" else "plumas"
		m.set_shader_parameter(&"normal_tex", _pbr(coat, "normal"))
		m.set_shader_parameter(&"orm_tex", _pbr(coat, "orm"))
	return m


static func _surface(set_name: String) -> ShaderMaterial:
	var m := shader_material("entorno")
	m.set_shader_parameter(&"albedo_tex", _pbr(set_name, "albedo"))
	m.set_shader_parameter(&"normal_tex", _pbr(set_name, "normal"))
	m.set_shader_parameter(&"orm_tex", _pbr(set_name, "orm"))
	if set_name in ["piedra_tallada", "piedra_sillar", "piedra_rustica", "ladrillo_oscuro", "losa", "adoquin", "roca"]:
		m.set_shader_parameter(&"acabado", 1)
	if set_name in ["madera_tabla", "madera_viga", "corteza", "corteza_muerta"]:
		m.set_shader_parameter(&"fibra", 1.0)
		m.set_shader_parameter(&"detalle", 0.38)
		m.set_shader_parameter(&"desgaste", 0.65)
	elif set_name in ["tela", "paja", "cuero"]:
		m.set_shader_parameter(&"desgaste", 0.15)
		m.set_shader_parameter(&"rugosidad", 1.12)
		m.set_shader_parameter(&"mojable", 0.5)
	elif set_name in ["marmol_aguja", "obsidiana", "cera"]:
		m.set_shader_parameter(&"detalle", 0.16)
		m.set_shader_parameter(&"variacion", 0.35)
		m.set_shader_parameter(&"rugosidad", 0.85)
	if set_name == "marmol_aguja": # la piedra de las Agujas, pulida
		m.set_shader_parameter(&"rugosidad", 0.5)
	m.set_shader_parameter(&"relieve", float(RELIEVE.get(set_name, 0.0)))
	if set_name in METALS:
		m.set_shader_parameter(&"detalle", 0.28)
		if set_name == "bronce":
			m.set_shader_parameter(&"patina", Color("42766b"))
		elif set_name == "hierro":
			m.set_shader_parameter(&"patina", Color("7d432b"))
		m.set_shader_parameter(&"metal", 0.45) # Sin sondas (bajo, mac): con 1.0 el hierro queda negro.
		m.set_shader_parameter(&"f0", METAL_F0[set_name])
		m.set_shader_parameter(&"albedo_medio", METAL_MEDIO[set_name])
		m.set_shader_parameter(&"acumula", 0.3)
		m.set_shader_parameter(&"variacion", 0.4)
	if set_name in ["cuero", "tela", "hueso", "cera", "oro"]:
		m.set_shader_parameter(&"acumula", 0.0)
	return m


static func _glow(set_name: String, color: Color, energy: float) -> ShaderMaterial:
	var m := _surface(set_name)
	m.set_shader_parameter(&"emision", color)
	m.set_shader_parameter(&"emision_energia", energy)
	m.set_shader_parameter(&"acumula", 0.0)
	return m


static func _crystal(color: Color, energy: float) -> ShaderMaterial:
	var m := shader_material("cristal")
	m.set_shader_parameter(&"color", color)
	m.set_shader_parameter(&"energia", energy)
	return m


## Presets: agua, agua_rio, agua_pantano, agua_hielo.
static func water(preset: StringName) -> ShaderMaterial:
	var m := shader_material("agua")
	if _waves == null:
		var fn := FastNoiseLite.new()
		fn.seed = 11
		fn.frequency = 0.03
		fn.fractal_octaves = 4
		var img := fn.get_seamless_image(256, 256)
		img.convert(Image.FORMAT_RGBA8)
		img.bump_map_to_normal_map(5.0)
		img.generate_mipmaps()
		_waves = ImageTexture.create_from_image(img)
	m.set_shader_parameter(&"normal_olas", _waves)
	if preset == &"agua_biomas":
		m.set_shader_parameter(&"mezclar_biomas", true)
		for tipo: String in ["rio", "pantano", "hielo"]:
			var params := _water_params(StringName("agua_" + tipo))
			for key: String in params:
				if key != "hielo":
					m.set_shader_parameter(tipo + "_" + key, params[key])
	else:
		var params := _water_params(preset)
		for key: String in params:
			m.set_shader_parameter(key, params[key])
	return m


static func _water_params(preset: StringName) -> Dictionary:
	match preset:
		&"agua_pantano":
			return {"color_somero": Color("2a331c"), "color_profundo": Color("070b04"), "color_espuma": Color("6f7a4a"),
				"claridad": 0.6, "olas_fuerza": 0.16, "flujo": Vector2(0.004, 0.003), "espuma_ancho": 0.25,
				"refraccion": 0.01, "rugosidad": 0.1}
		&"agua_rio":
			return {"color_somero": Color("3f625c"), "color_profundo": Color("0c2430"), "claridad": 1.8,
				"olas_fuerza": 0.65, "flujo": Vector2(0.09, 0.02), "espuma_ancho": 0.5}
		&"agua_hielo":
			return {"color_somero": Color("7aa9bd"), "color_profundo": Color("14374c"), "color_espuma": Color("c8dbe6"),
				"claridad": 1.2, "olas_fuerza": 0.12, "hielo": 1.0, "espuma_ancho": 0.4}
	return {}


static func _foliage(n: String) -> ShaderMaterial:
	var d: Array = FOLIAGE[n]
	var m := shader_material("follaje")
	var tex: Texture2D
	# The painted atlases live next to the nature kit; its UVs index their quadrants.
	if ResourceLoader.exists(NAT % n):
		tex = load(NAT % n)
	else:
		tex = _leaf_card(Color(String(d[0])), n.begins_with("agujas"))
	m.set_shader_parameter(&"albedo_tex", tex)
	var relief := "res://assets/textures/nat/%s_relieve.png" % n
	if ResourceLoader.exists(relief):
		m.set_shader_parameter(&"relieve_tex", load(relief))
		m.set_shader_parameter(&"con_relieve", true)
	m.set_shader_parameter(&"translucidez", Color(String(d[1])))
	m.set_shader_parameter(&"viento", float(d[2]))
	# Pinos, juncos y nenúfares no pierden las hojas.
	m.set_shader_parameter(&"caduca", 0.0 if n.begins_with("agujas") or n in ["junco", "nenufar"] else 1.0)
	return m


## Terrain material. `layers`: the 8 layer indices (TERRAIN_LAYERS) weighted by control0.rgba + control1.rgba.
static func terrain_material(control0: Texture2D, control1: Texture2D, layers: PackedInt32Array,
		origin: Vector2, size: Vector2, cliff_layer: int = 5) -> ShaderMaterial:
	var m := shader_material("terreno")
	if _terrain.is_empty():
		for kind: String in ["albedo", "normal", "orm"]:
			_terrain.append(_terrain_array(kind))
	m.set_shader_parameter(&"terreno_albedo", _terrain[0])
	m.set_shader_parameter(&"terreno_normal", _terrain[1])
	m.set_shader_parameter(&"terreno_orm", _terrain[2])
	m.set_shader_parameter(&"control0", control0)
	m.set_shader_parameter(&"control1", control1)
	var ids := layers.duplicate()
	ids.resize(8)
	m.set_shader_parameter(&"capas", ids)
	m.set_shader_parameter(&"capa_acantilado", cliff_layer)
	m.set_shader_parameter(&"terreno_origen", origin)
	m.set_shader_parameter(&"terreno_tam", size)
	return m


## The vertical strip should be imported as Texture2DArray (1x16); a plain texture is sliced at runtime.
static func _terrain_array(kind: String) -> TextureLayered:
	var path := "res://assets/textures/pbr/terreno_%s.png" % kind
	var images: Array[Image] = []
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is TextureLayered:
			return res
		# shortcut: uncompressed VRAM when the strip is not imported as array; fix the .import to reclaim it.
		var strip := (res as Texture2D).get_image()
		if strip.is_compressed():
			strip.decompress()
		strip.clear_mipmaps()
		var side := strip.get_width()
		for i in TERRAIN_LAYERS.size():
			images.append(strip.get_region(Rect2i(0, i * side, side, side)))
	else:
		for i in TERRAIN_LAYERS.size():
			images.append(_placeholder_image(Color(TERRAIN_COLORS[i]), kind, i))
	for img in images:
		img.generate_mipmaps(kind == "normal")
	var arr := Texture2DArray.new()
	arr.create_from_images(images)
	return arr


static func _pbr(set_name: String, kind: String) -> Texture2D:
	var path := PBR % [set_name, kind]
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			return tex
	var img := _placeholder_image(Color(String(SETS[set_name])), kind, set_name.hash())
	img.generate_mipmaps(kind == "normal")
	return ImageTexture.create_from_image(img)


static func _placeholder_image(color: Color, kind: String, seed_value: int) -> Image:
	var fn := FastNoiseLite.new()
	fn.seed = seed_value
	fn.frequency = 0.02
	fn.fractal_octaves = 4
	var img := fn.get_seamless_image(256, 256)
	img.convert(Image.FORMAT_RGBA8)
	if kind == "normal":
		img.bump_map_to_normal_map(4.0)
		return img
	var data := img.get_data()
	var orm := kind == "orm"
	for i in range(0, data.size(), 4):
		var v := data[i] / 255.0
		if orm:
			# R = AO, G = roughness, B = height (terrain) — metal is scaled by the `metal` uniform.
			data[i] = int(lerpf(0.7, 1.0, v) * 255.0)
			data[i + 1] = 215
			data[i + 2] = int(v * 255.0)
		else:
			var k := 0.8 + v * 0.4
			data[i] = mini(int(color.r * k * 255.0), 255)
			data[i + 1] = mini(int(color.g * k * 255.0), 255)
			data[i + 2] = mini(int(color.b * k * 255.0), 255)
	return Image.create_from_data(256, 256, false, Image.FORMAT_RGBA8, data)


static func _make_noise_rgba() -> ImageTexture:
	var out := PackedByteArray()
	out.resize(256 * 256 * 4)
	for c in 4:
		var fn := FastNoiseLite.new()
		fn.seed = 101 + c * 17
		fn.frequency = 0.02 if c < 3 else 0.09
		fn.fractal_octaves = 4
		var img := fn.get_seamless_image(256, 256)
		img.convert(Image.FORMAT_L8)
		var data := img.get_data()
		for i in data.size():
			out[i * 4 + c] = data[i]
	var full := Image.create_from_data(256, 256, false, Image.FORMAT_RGBA8, out)
	full.generate_mipmaps()
	return ImageTexture.create_from_image(full)


## Procedural alpha card (a cluster of leaves or needles) until a painted one exists.
static func _leaf_card(color: Color, needles: bool) -> ImageTexture:
	var img := Image.create_empty(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(color, 0.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(color)
	for i in (260 if needles else 120):
		var c := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * 104.0 + Vector2(128, 128)
		var dir := Vector2.from_angle((c - Vector2(128, 128)).angle() + rng.randf_range(-0.7, 0.7))
		var half := Vector2(rng.randf_range(16.0, 27.0), rng.randf_range(2.0, 3.0) if needles else rng.randf_range(7.0, 12.0))
		var shade := rng.randf_range(0.65, 1.45)
		var r := int(half.x) + 1
		for y in range(maxi(int(c.y) - r, 0), mini(int(c.y) + r, 256)):
			for x in range(maxi(int(c.x) - r, 0), mini(int(c.x) + r, 256)):
				var q := Vector2(x, y) - c
				var lx := q.dot(dir) / half.x
				var ly := q.dot(dir.orthogonal()) / half.y
				if lx * lx + ly * ly <= 1.0:
					var k := shade * (1.0 if ly > 0.12 else 0.78) * (1.25 if absf(ly) < 0.12 else 1.0)
					img.set_pixel(x, y, Color(color.r * k, color.g * k, color.b * k, 1.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

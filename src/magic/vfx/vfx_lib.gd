class_name VfxLib
extends RefCounted
## Shared caches and builders for every effect. Nothing here allocates GPU resources per cast
## except nodes: materials, meshes, textures and particle process materials are built once.

const SHADERS := "res://assets/shaders/vfx/"
const TEX := "res://assets/textures/vfx/"
## core (bright) / mid (saturated) / dark (falloff)
const PALETTE := {
	&"fuego": [Color("ffe9a0"), Color("ff6a10"), Color("6e0d04")],
	&"hielo": [Color("e4fcff"), Color("4fe3ff"), Color("08325e")],
	&"electricidad": [Color("f1e6ff"), Color("9a55ff"), Color("21066a")],
	&"oscuridad": [Color("c98bff"), Color("6a1fb0"), Color("0c0216")],
	&"arcano": [Color("ffd6f1"), Color("ff2fb3"), Color("52054a")],
	&"gravedad": [Color("b9c0ff"), Color("3a3cff"), Color("06051f")],
	&"veneno": [Color("b9e85a"), Color("6fbf1f"), Color("173a05")],
	&"sangre": [Color("e8483a"), Color("a81410"), Color("3a0303")],
	&"zarza": [Color("8f8a4a"), Color("3f5a22"), Color("4a3620")],
	&"flor": [Color("fff4d0"), Color("ff8fc8"), Color("7a2a5a")],
	&"fisico": [Color("ffffff"), Color("d8d4c8"), Color("3a3832")]}
const MAX_LIGHTS := 14
const MAX_TRANSIENT := 48

## Harness: effects do not advance by themselves, the caller steps them with advance().
static var manual := false

static var _cache: Dictionary = {}
static var _lights := 0
static var _transient: Array[Node] = []

static func pal(element: StringName) -> Array:
	return PALETTE.get(element, PALETTE[&"fisico"])

static func particle_factor() -> float:
	var tree := Engine.get_main_loop() as SceneTree
	var intensity := clampf(float(SettingsService.get_value(&"video",&"skill_particles"))/100.0,0.35,1.25)
	var q := tree.root.get_node_or_null(^"GfxQuality")
	if q:
		var v: Variant = q.call(&"get_value", "particulas")
		if v != null:
			return float(v)*intensity
	return intensity

static func setting(key: StringName) -> float:
	var tree := Engine.get_main_loop() as SceneTree
	var s := tree.root.get_node_or_null(^"SettingsService")
	if s:
		var v: Variant = s.call(&"get_value", &"accessibility", key)
		if v != null:
			return float(v)
	return 1.0

static func shake(strength: float, seconds: float) -> void:
	var bus := (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"EventBus")
	if bus and setting(&"shake") > 0.0:
		bus.emit_signal(&"screen_shake", strength, seconds)

# ---------------- textures ----------------

static func noise() -> Texture2D:
	if _cache.has(&"noise"):
		return _cache[&"noise"]
	var path := TEX + "ruido_rgba.png"
	if ResourceLoader.exists(path):
		_cache[&"noise"] = load(path)
		return _cache[&"noise"]
	var layers: Array[Image] = []
	for i in 4:
		var n := FastNoiseLite.new()
		n.seed = 11 + i * 37
		n.noise_type = FastNoiseLite.TYPE_CELLULAR if i == 3 else FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = [0.018, 0.03, 0.014, 0.05][i]
		n.fractal_octaves = 4
		layers.append(n.get_seamless_image(256, 256))
	var data := PackedByteArray()
	data.resize(256 * 256 * 4)
	for c in 4:
		var src := layers[c]
		src.convert(Image.FORMAT_L8)
		var bytes := src.get_data()
		for p in 256 * 256:
			data[p * 4 + c] = bytes[p]
	var img := Image.create_from_data(256, 256, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	_cache[&"noise"] = ImageTexture.create_from_image(img)
	return _cache[&"noise"]

static func texture(name: String) -> Texture2D:
	var path := TEX + name + ".png"
	return load(path) if ResourceLoader.exists(path) else null

## runa_<element>.png, or a generated magic circle until the texture exists.
static func sigil(element: StringName) -> Texture2D:
	var key := "sigil_" + element
	if _cache.has(key):
		return _cache[key]
	var t := texture("runa_" + element)
	if t == null:
		const N := 256
		var img := Image.create_empty(N, N, true, Image.FORMAT_RGBA8)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(element)
		var lines: Array[PackedVector2Array] = []
		var sides := 3 + rng.randi() % 4
		for k in 2:
			for i in sides:
				var a := TAU * i / sides + k * PI / sides
				lines.append(PackedVector2Array([Vector2.from_angle(a) * 0.7, Vector2.from_angle(a + TAU / sides) * 0.7]))
		for g in 14:
			var c := Vector2.from_angle(TAU * g / 14.0) * 0.82
			var last := c + Vector2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05))
			for s in 3:
				var next := c + Vector2(rng.randf_range(-0.055, 0.055), rng.randf_range(-0.055, 0.055))
				lines.append(PackedVector2Array([last, next]))
				last = next
		for y in N:
			for x in N:
				var p := Vector2(x, y) / (N * 0.5) - Vector2.ONE
				var r := p.length()
				var d := minf(absf(r - 0.95), absf(r - 0.7))
				d = minf(d, absf(r - 0.3) + 0.004)
				for l in lines:
					d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, l[0], l[1])))
				var v := clampf(1.0 - (d - 0.006) / 0.012, 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, v))
		img.generate_mipmaps()
		t = ImageTexture.create_from_image(img)
	_cache[key] = t
	return t

# ---------------- materials ----------------

## One material per (shader, parameter set). Per-effect values go through instance uniforms.
static func mat(shader: String, params: Dictionary = {}) -> ShaderMaterial:
	var key := shader + str(params)
	if not _cache.has(key):
		var m := ShaderMaterial.new()
		m.shader = load(SHADERS + shader + ".gdshader")
		m.set_shader_parameter(&"noise_tex", noise())
		for k: StringName in params:
			m.set_shader_parameter(k, params[k])
		_cache[key] = m
	return _cache[key]

static func paint(g: GeometryInstance3D, element: StringName, extra: Dictionary = {}) -> void:
	var p := pal(element)
	g.set_instance_shader_parameter(&"col_core", p[0])
	g.set_instance_shader_parameter(&"col_mid", p[1])
	g.set_instance_shader_parameter(&"col_dark", p[2])
	for k: StringName in extra:
		g.set_instance_shader_parameter(k, extra[k])

# ---------------- meshes ----------------

static func mesh(kind: StringName) -> Mesh:
	if _cache.has(kind):
		return _cache[kind]
	var m: Mesh
	match kind:
		&"ico":
			m = Piezas.efecto(&"ico")
		&"sphere": # lentes y ondas de distorsión: redondas a propósito
			var s := SphereMesh.new()
			s.radius = 1.0
			s.height = 2.0
			s.radial_segments = 40
			s.rings = 20
			m = s
		&"box":
			var b := BoxMesh.new()
			b.size = Vector3(2, 2, 2)
			m = b
		&"quad":
			var q := QuadMesh.new()
			q.size = Vector2(2, 2)
			m = q
		&"floor_quad":
			var q := QuadMesh.new()
			q.size = Vector2(2, 2)
			q.orientation = PlaneMesh.FACE_Y
			m = q
		&"tongue", &"shard", &"shard_b", &"rock", &"craneo", &"hueso", &"cabeza_dragon", &"mano":
			m = Piezas.efecto(kind)
		&"torus":
			var t := TorusMesh.new()
			t.inner_radius = 0.965
			t.outer_radius = 1.0
			t.rings = 64
			t.ring_segments = 6
			m = t
		&"capsule":
			var c := CapsuleMesh.new()
			c.radius = 1.0
			c.height = 3.0
			c.radial_segments = 20
			c.rings = 8
			m = c
	_cache[kind] = m
	return m

## Mesh instance with a shared material and element colours.
static func part(parent: Node3D, kind: StringName, material: Material, element: StringName = &"",
		scale := Vector3.ONE, pos := Vector3.ZERO, extra: Dictionary = {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(kind)
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.scale = scale
	mi.position = pos
	parent.add_child(mi)
	if element != &"":
		paint(mi, element, extra)
	return mi

# ---------------- lights ----------------

## Shadowless, distance-faded; skipped when too many effect lights are alive.
static func light(parent: Node3D, color: Color, energy: float, reach: float, pos := Vector3.ZERO) -> OmniLight3D:
	if _lights >= MAX_LIGHTS:
		return null
	var holder := SpellVfx.effects_root()
	var l := Pool.take(holder, &"luz") as OmniLight3D
	if not l:
		l = OmniLight3D.new()
		l.set_meta(&"pool_holder", weakref(holder))
	l.transform = Transform3D.IDENTITY
	l.visible = true
	l.light_negative = false
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	l.omni_attenuation = 1.4
	l.position = pos
	l.distance_fade_enabled = true
	l.distance_fade_begin = 35.0
	l.distance_fade_length = 10.0
	l.light_volumetric_fog_energy = 1.4
	_lights += 1
	if not l.tree_exiting.is_connected(_light_gone):
		l.tree_exiting.connect(_light_gone, CONNECT_ONE_SHOT)
	parent.add_child(l)
	l.reset_physics_interpolation()
	return l

static func _light_gone() -> void:
	_lights -= 1

## Devuelve a la reserva las luces de un efecto que se va.
static func reclaim_lights(effect: Node) -> void:
	for n: Node in effect.find_children("*", "OmniLight3D", true, false):
		if not n.has_meta(&"pool_holder"):
			continue
		var holder: Variant = (n.get_meta(&"pool_holder") as WeakRef).get_ref()
		if holder:
			Pool.give(holder, &"luz", n, MAX_LIGHTS)

## Caps one-shot effects: the oldest is dropped first.
static func track(n: Node) -> void:
	for i in range(_transient.size() - 1, -1, -1):
		if not is_instance_valid(_transient[i]) or _transient[i].is_queued_for_deletion():
			_transient.remove_at(i)
	while _transient.size() >= MAX_TRANSIENT:
		(_transient.pop_front() as Node).queue_free()
	_transient.append(n)

# ---------------- precarga de combate ----------------

const SFX := "res://assets/audio/sfx/"
const LOOT := "res://assets/models/env/botin/"

## Todo lo que se cargaba o compilaba recién al primer golpe o hechizo. Se llama durante la pantalla de
## carga con `parent` a la vista: lo que dibuja cuelga de él y se libera con él.
static func warmup_combat(parent: Node3D) -> void:
	# Sonidos y botín: cargados y retenidos, el load() del primer uso ya no va al disco.
	for dir: String in [SFX, LOOT]:
		if _cache.has(dir):
			continue
		var held: Array[Resource] = []
		for file in ResourceLoader.list_directory(dir):
			if file.ends_with(".wav") or file.ends_with(".glb"):
				held.append(load(dir + file))
		_cache[dir] = held
	# Sombreadores de magia que el precalentado por elemento puede no tocar.
	for kind: String in ["decal", "flame", "flare", "sigil"]:
		part(parent, &"quad", mat(kind), &"arcano")
	for preset: StringName in VfxParticles.PRESETS:
		VfxParticles.add(parent, preset, &"fuego", 1.0, 0.1, 0.2, true)
	var layer := CanvasLayer.new()
	var rect := ColorRect.new()
	rect.size = Vector2(2, 2)
	rect.material = mat("screen")
	layer.add_child(rect)
	parent.add_child(layer)
	# Proyectiles de cada elemento (los tuyos y los enemigos) y la flecha.
	for element: StringName in SpellFactory.ELEMENTS:
		var spec := SpellSpec.new()
		spec.element = element
		spec.form = &"proyectil"
		spec.modifier = &"ninguno"
		spec.color = SpellVfx.color_of(element)
		parent.add_child(SpellVfx.projectile(spec))
	parent.add_child(ViewmodelMeshes.arrow())
	# Golpes: esquirlas, estallidos, chispas y escombros.
	var burst_ball := SphereMesh.new()
	burst_ball.radius = 0.05
	burst_ball.height = 0.1
	burst_ball.material = EnemyFx.fade_near(EnemyFx.glow_material(Color.WHITE, 4.0))
	var debris: Array[Mesh] = [burst_ball]
	for kind: StringName in EnemyFx.DEBRIS:
		debris.append(EnemyFx.debris_mesh(kind))
	var spark := BoxMesh.new()
	spark.size = Vector3(0.012, 0.012, 0.04)
	spark.material = EnemyFx.glow_material(Color.WHITE, 4.0)
	debris.append(spark)
	for m in debris:
		var p := CPUParticles3D.new()
		p.mesh = m
		p.amount = 4
		p.particle_flag_align_y = true
		parent.add_child(p)
	for kind: StringName in EnemyFx.BREAKS:
		EnemyFx.shatter(parent, kind, Vector3.UP)
	for chunk: Node in parent.get_tree().get_nodes_in_group(&"escombros"):
		chunk.reparent(parent)
	# Avisos en el piso, rayos y charcos enemigos, trazos de técnica y cartel de élite.
	var flat: Array[Material] = [EnemyFx.material(Telegraph.CODE), EnemyFx.glow_material(Color.WHITE, 5.0, 0.75)]
	var trace := EnemyFx.fade_near(EnemyFx.glow_material(Color.WHITE, 1.0, 0.99))
	trace.vertex_color_use_as_albedo = true
	trace.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	trace.cull_mode = BaseMaterial3D.CULL_DISABLED
	flat.append(trace)
	for m in flat:
		part(parent, &"quad", m)
	var label := Label3D.new()
	label.text = "◆ 0123456789"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)
	# Lo que cae al primer enemigo muerto.
	for n: Node3D in [LootLook.kit("bolsa"), LootLook.kit("monedas"), LootLook.of_resource(&"oro", 99), SpellVfx.rarity_beam(&"legendario")]:
		parent.add_child(n)

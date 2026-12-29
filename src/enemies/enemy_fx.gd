class_name EnemyFx
extends RefCounted
## Sonido, brillo, disolución y partículas de enemigos (solo presentación).

const ELEMENT_COLORS := {
	&"fisico": Color(1.0, 0.45, 0.2), &"fuego": Color(1.0, 0.45, 0.08), &"hielo": Color(0.3, 0.88, 1.0),
	&"electricidad": Color(0.65, 0.42, 1.0), &"oscuridad": Color(0.45, 0.14, 0.75), &"arcano": Color(1.0, 0.18, 0.7),
	&"gravedad": Color(0.25, 0.28, 1.0), &"veneno": Color(0.45, 0.85, 0.15),
}
const OVERLAY := "shader_type spatial;
render_mode blend_add, depth_draw_never, unshaded, shadows_disabled;
uniform vec3 tint : source_color = vec3(0.0);
uniform vec3 glow_color : source_color = vec3(1.0, 0.45, 0.1);
uniform float glow = 0.0;
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = tint * (0.12 + rim * 0.6) + glow_color * glow * (0.35 + rim * 2.2);
}"
const DISSOLVE := "shader_type spatial;
render_mode cull_disabled;
uniform float amount = 0.0;
uniform vec3 edge : source_color = vec3(1.0, 0.5, 0.15);
varying vec3 wp;
float h(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = h(floor(wp * 22.0));
	if (n < amount) { discard; }
	ALBEDO = vec3(0.07, 0.065, 0.06);
	EMISSION = edge * step(n, amount + 0.12) * 5.0;
}"

static var _shaders: Dictionary = {}

static func shader(code: String) -> Shader:
	if not _shaders.has(code):
		var s := Shader.new()
		s.code = code
		_shaders[code] = s
	return _shaders[code]

static func color(element: StringName) -> Color:
	return ELEMENT_COLORS.get(element, Color.WHITE)

static func material(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader(code)
	return m

## Sonido 3D de un disparo (AudioService ignora los ids sin archivo).
static func sound(_ctx: Node, id: String, pos: Vector3, db: float = 0.0) -> void:
	AudioService.play(StringName(id), pos, 0.08, db)

## Contenedor de efectos: World.effects si el enemigo cuelga de un World, si no la escena actual.
static func root_of(ctx: Node) -> Node:
	var n := ctx.get_parent()
	while n:
		var fx: Variant = n.get(&"effects")
		if fx is Node3D:
			return fx
		n = n.get_parent()
	return ctx.get_tree().root

static func meshes(node: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	out.assign(node.find_children("*", "MeshInstance3D", true, false))
	return out

## Hilo tenue que anticipa por dónde va a pasar un rayo.
static func beam_charge(ctx: Node, from: Vector3, to: Vector3) -> void:
	EnemyAttacks.beam_visual(ctx, from, to, &"arcano", 0.05)
	sound(ctx, "aviso_proyectil", from)

# Cada contenedor posee su reserva. La escena libera los nodos al cambiar de mapa.
static func take_cached(parent: Node, key: StringName) -> Node:
	var pool: Array = parent.get_meta(key, [])
	while not pool.is_empty():
		var cached: Node = (pool.pop_back() as WeakRef).get_ref()
		if is_instance_valid(cached) and not cached.is_queued_for_deletion():
			cached.process_mode = Node.PROCESS_MODE_INHERIT
			cached.set(&"visible", true)
			return cached
	return null

static func cache(node: Node3D, key: StringName, limit: int) -> void:
	var parent := node.get_parent()
	if not parent or not parent is Node3D or node.is_queued_for_deletion():
		node.queue_free()
		return
	var pool: Array = parent.get_meta(key, [])
	if pool.size() >= limit:
		node.queue_free()
		return
	node.hide()
	node.process_mode = Node.PROCESS_MODE_DISABLED
	pool.append(weakref(node))
	parent.set_meta(key, pool)

static func burst(ctx: Node, pos: Vector3, col: Color, amount: int = 24, speed: float = 4.0) -> void:
	if not ctx.is_inside_tree():
		return
	var holder := root_of(ctx)
	var p := take_cached(holder, &"burst_pool") as CPUParticles3D
	if p:
		p.global_position = pos
		p.amount = amount
		p.initial_velocity_min = speed * 0.4
		p.initial_velocity_max = speed
		(p.mesh.material as StandardMaterial3D).albedo_color = Color(col.r * 4.0, col.g * 4.0, col.b * 4.0)
		p.restart()
		p.emitting = true
		return
	p = CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = amount
	p.lifetime = 0.7
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -5, 0)
	var q := SphereMesh.new()
	q.radius = 0.05
	q.height = 0.1
	q.radial_segments = 6
	q.rings = 3
	q.material = fade_near(glow_material(col, 4.0))
	p.mesh = q
	p.position = pos
	p.finished.connect(cache.bind(p, &"burst_pool", 32))
	holder.add_child(p)
	p.emitting = true

static func glow_material(col: Color, energy: float, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r * energy, col.g * energy, col.b * energy, alpha)
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

## Lo que nace a menos de 0,6 m de la cámara se desvanece: era la mancha blanca de las técnicas.
static func fade_near(m: StandardMaterial3D) -> StandardMaterial3D:
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = 0.6
	m.distance_fade_max_distance = 1.0
	return m

## Lo que salta al golpear: [color, gravedad, velocidad, dispersión, tamaño, brillo, cantidad].
const DEBRIS := {
	&"carne": [Color("8a0f14"), -11.0, 4.5, 24.0, Vector3(0.018, 0.05, 0.018), 1.0, 16],
	&"hueso": [Color("d9cfae"), -13.0, 4.0, 50.0, Vector3(0.022, 0.065, 0.018), 1.0, 12],
	&"piedra": [Color("7d7a72"), -14.0, 3.5, 55.0, Vector3(0.04, 0.035, 0.04), 1.0, 12],
	&"cristal": [Color("8fe9ff"), -10.0, 4.5, 55.0, Vector3(0.016, 0.075, 0.016), 2.5, 14],
	&"planta": [Color("5c7a2a"), -5.0, 3.0, 60.0, Vector3(0.045, 0.006, 0.03), 1.0, 14],
	&"madera": [Color("9a6a36"), -12.0, 3.8, 45.0, Vector3(0.012, 0.09, 0.012), 1.0, 14],
	&"metal": [Color("ffc24a"), -9.0, 6.5, 40.0, Vector3(0.007, 0.07, 0.007), 5.0, 22],
	&"espectro": [Color("a579ff"), 1.5, 2.2, 70.0, Vector3(0.022, 0.022, 0.022), 3.0, 14],
	&"tierra": [Color("8d7a5c"), -6.0, 1.8, 80.0, Vector3(0.05, 0.03, 0.05), 1.0, 10],
}
static var _bits: Dictionary = {}

## De qué está hecho el que recibe.
static func surface_of(target: Combatant) -> StringName:
	var enemy := target.body() as Enemy
	return surface_of_def(enemy.def) if enemy else &"carne"

static func surface_of_def(def: EnemyDefinition) -> StringName:
	var id := String(def.id)
	if def.tags.has(&"humano"):
		return &"metal" if def.tags.has(&"escudo") or id == "capitan_ferro" else &"carne"
	for k: String in ["esbirro_oseo", "guardian_musgo", "guardian_hielo", "coloso_prismatico", "devorador", "guardian", "coloso", "custodio", "espectro", "madre_ecos"]:
		if id.begins_with(k):
			return {"esbirro_oseo": &"hueso", "guardian_musgo": &"planta", "guardian_hielo": &"cristal", "coloso_prismatico": &"cristal",
				"devorador": &"cristal", "guardian": &"piedra", "coloso": &"piedra", "custodio": &"piedra", "espectro": &"espectro", "madre_ecos": &"espectro"}[k]
	return &"carne"

static func wall_kind(node: Node) -> StringName:
	for i in 3:
		if not node:
			break
		var tag := String(node.get_meta(&"superficie", node.name)).to_lower()
		if "madera" in tag or "wood" in tag or "caja" in tag or "barril" in tag or "puerta" in tag:
			return &"madera"
		node = node.get_parent()
	return &"piedra"

static func debris_mesh(kind: StringName) -> BoxMesh:
	if not _bits.has(kind):
		var d: Array = DEBRIS[kind]
		var mesh := BoxMesh.new()
		mesh.size = d[4]
		var mat := glow_material(d[0], d[5])
		# Chispas y esquirlas brillan; lo demás toma la luz del lugar.
		if float(d[5]) <= 1.0:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		mesh.material = fade_near(mat)
		_bits[kind] = mesh
	return _bits[kind]

static func impact(ctx: Node, pos: Vector3, direction: Vector3, kind: StringName, heavy := false) -> void:
	if not ctx.is_inside_tree() or not DEBRIS.has(kind):
		return
	var d: Array = DEBRIS[kind]
	var holder := root_of(ctx)
	var key := StringName("impact_" + kind)
	var p := take_cached(holder, key) as CPUParticles3D
	var fresh := p == null
	if fresh:
		p = CPUParticles3D.new()
		p.one_shot = true
		p.explosiveness = 0.95
		p.lifetime = 0.55
		p.spread = d[3]
		p.gravity = Vector3(0, d[1], 0)
		p.particle_flag_align_y = true
		p.mesh = debris_mesh(kind)
		p.finished.connect(cache.bind(p, key, 8))
		holder.add_child(p)
	p.amount = roundi(float(d[6]) * (1.6 if heavy else 1.0))
	p.initial_velocity_min = float(d[2]) * 0.35
	p.initial_velocity_max = float(d[2]) * (1.3 if heavy else 1.0)
	p.direction = (direction + Vector3.UP * 0.25).normalized()
	p.global_position = pos
	p.restart()
	p.emitting = true

## Criaturas que no son de carne: al morir se les caen partes. Tope global para no juntar escombros.
const BREAKS: Array[StringName] = [&"hueso", &"piedra", &"cristal", &"planta"]
const CHUNKS_MAX := 36

class Chunk extends MeshInstance3D:
	var velocity := Vector3.ZERO
	var spin := Vector3.ZERO
	var floor_y := 0.0
	var life := 2.6

	func _process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			queue_free()
			return
		velocity.y -= 12.0 * delta
		position += velocity * delta
		if position.y < floor_y:
			position.y = floor_y
			velocity = Vector3(velocity.x * 0.55, -velocity.y * 0.35, velocity.z * 0.55)
			spin *= 0.6
		var size := scale.x
		basis = Basis.from_euler(spin * delta) * basis.orthonormalized()
		scale = Vector3.ONE * (size if life > 0.5 else size * (1.0 - delta / (life + delta)))

static func shatter(ctx: Node3D, kind: StringName, direction: Vector3, height := 1.7) -> int:
	if not ctx.is_inside_tree() or not BREAKS.has(kind):
		return 0
	var key := "chunk_" + kind
	if not _bits.has(key):
		var mesh := VfxLib.mesh(&"rock" if kind == &"piedra" else (&"shard" if kind == &"cristal" else &"ico")).duplicate() as Mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = DEBRIS[kind][0]
		mat.roughness = 0.25 if kind == &"cristal" else 0.9
		if kind == &"cristal":
			mat.emission_enabled = true
			mat.emission = DEBRIS[kind][0]
		for i in mesh.get_surface_count():
			if mesh is ArrayMesh:
				(mesh as ArrayMesh).surface_set_material(i, fade_near(mat))
		if mesh is PrimitiveMesh:
			(mesh as PrimitiveMesh).material = fade_near(mat)
		_bits[key] = mesh
	var holder := root_of(ctx)
	var room := CHUNKS_MAX - ctx.get_tree().get_node_count_in_group(&"escombros")
	var count := clampi(room, 0, 8)
	for i in count:
		var c := Chunk.new()
		c.mesh = _bits[key]
		c.add_to_group(&"escombros")
		var size := randf_range(0.06, 0.15) * clampf(height / 1.7, 0.6, 2.0)
		c.scale = Vector3.ONE * size
		c.floor_y = ctx.global_position.y + size * 0.5
		c.velocity = direction.normalized() * randf_range(0.5, 2.5) + Vector3(randf_range(-1.8, 1.8), randf_range(1.0, 4.0), randf_range(-1.8, 1.8))
		c.spin = Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))
		holder.add_child(c)
		c.global_position = ctx.global_position + Vector3(randf_range(-0.25, 0.25), randf_range(0.3, 0.9) * height, randf_range(-0.25, 0.25))
	return count

static func ground_point(world: World3D, pos: Vector3, depth: float = 30.0) -> Vector3:
	# En ladera, un punto a la altura del centro del grupo queda enterrado: el rayo saldría de abajo de la tierra.
	var ground := World.ground_y(pos)
	pos.y = maxf(pos.y, ground)
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 1.5, pos + Vector3.DOWN * depth, 1)
	var hit := world.direct_space_state.intersect_ray(q)
	if hit:
		return hit.position
	return Vector3(pos.x, ground, pos.z) if ground > -INF else pos

## Lugar donde puede aparecer alguien que viene de `from`: nunca del otro lado de una pared ni sobre un vacío.
static func free_spot(world: World3D, from: Vector3, want: Vector3) -> Vector3:
	var a := from + Vector3.UP
	var b := Vector3(want.x, a.y, want.z)
	var hit := world.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1))
	if hit:
		b = a + a.direction_to(b) * maxf(a.distance_to(hit.position) - 0.7, 0.0)
	var down := world.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(b, b + Vector3.DOWN * 3.0, 1))
	return down.position if down else from

static func clear_line(world: World3D, from: Vector3, to: Vector3) -> bool:
	return world.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1)).is_empty()

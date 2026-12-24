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

static func burst(ctx: Node, pos: Vector3, col: Color, amount: int = 24, speed: float = 4.0) -> void:
	if not ctx.is_inside_tree():
		return
	var p := CPUParticles3D.new()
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
	q.material = glow_material(col, 4.0)
	p.mesh = q
	p.position = pos
	p.finished.connect(p.queue_free)
	root_of(ctx).add_child(p)
	p.emitting = true

static func glow_material(col: Color, energy: float, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r * energy, col.g * energy, col.b * energy, alpha)
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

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

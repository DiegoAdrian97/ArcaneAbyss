class_name Telegraph
extends MeshInstance3D
## Marca en el suelo de un ataque en preparación: círculo, cono o línea que se llena hasta el impacto.

const CODE := "shader_type spatial;
render_mode blend_add, depth_draw_never, unshaded, cull_disabled, shadows_disabled;
uniform vec3 color : source_color = vec3(1.0, 0.3, 0.1);
uniform float progress = 0.0;
void fragment() {
	float d = UV.x;
	float a = 0.14 + step(d, progress) * 0.28;
	a += smoothstep(0.9, 1.0, d) * 0.7 + smoothstep(0.05, 0.0, abs(d - progress)) * 0.6;
	ALBEDO = color * a * 1.6;
}"

var duration: float = 1.0
var elapsed: float = 0.0
var _suelto := false

## Marcas guardadas para reusar.
const IDLE := 16

## shape: &"circle" (size=radio), &"cone" (size=radio, extra=ángulo°), &"line" (size=largo, extra=ancho).
## suelto: nadie guarda la referencia, así que la marca se puede reciclar.
static func spawn(ctx: Node, shape: StringName, origin: Vector3, facing: Vector3, size: float, extra: float, col: Color, time: float, suelto := false) -> Telegraph:
	Coop.show("marca", [String(shape), origin, facing, size, extra, col, time])
	var holder := EnemyFx.root_of(ctx)
	var t: Telegraph = Pool.take(holder, &"marca") as Telegraph if suelto else null
	if not t:
		t = Telegraph.new()
		t.material_override = EnemyFx.material(CODE)
	t._suelto = suelto
	t.elapsed = 0.0
	t.duration = maxf(time, 0.05)
	var m := t.material_override as ShaderMaterial
	m.set_shader_parameter(&"progress", 0.0)
	m.set_shader_parameter(&"color", col)
	t.mesh = _shape_mesh(shape, size, extra)
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var f := Vector3(facing.x, 0.0, facing.z)
	var yaw := atan2(-f.x, -f.z) if f.length_squared() > 0.001 else 0.0
	t.transform = Transform3D(Basis(Vector3.UP, yaw), origin + Vector3.UP * 0.06)
	holder.add_child(t)
	t.reset_physics_interpolation()
	return t

static var _shapes: Dictionary = {} ## [forma, tamaño, ancho] -> malla: los ataques repiten siempre las mismas

static func _shape_mesh(shape: StringName, size: float, extra: float) -> ArrayMesh:
	var key := [shape, snappedf(size, 0.01), snappedf(extra, 0.01)]
	if not _shapes.has(key):
		if _shapes.size() >= 128:
			_shapes.clear()
		_shapes[key] = _build(shape, size, extra)
	return _shapes[key]

static func _build(shape: StringName, size: float, extra: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if shape == &"line":
		var w := extra * 0.5
		for v: Array in [[-w, 0.0], [w, 0.0], [w, 1.0], [-w, 0.0], [w, 1.0], [-w, 1.0]]:
			st.set_uv(Vector2(v[1], 0.0))
			st.add_vertex(Vector3(v[0], 0.0, -size * v[1]))
	else:
		var arc := TAU if shape == &"circle" else deg_to_rad(extra)
		var steps := 36
		for i in steps:
			var a0 := -arc * 0.5 + arc * i / steps
			var a1 := -arc * 0.5 + arc * (i + 1) / steps
			st.set_uv(Vector2.ZERO)
			st.add_vertex(Vector3.ZERO)
			for a: float in [a0, a1]:
				st.set_uv(Vector2(1.0, 0.0))
				st.add_vertex(Vector3(-sin(a) * size, 0.0, -cos(a) * size))
	return st.commit()

func _physics_process(delta: float) -> void:
	elapsed += delta
	(material_override as ShaderMaterial).set_shader_parameter(&"progress", clampf(elapsed / duration, 0.0, 1.0))
	if elapsed >= duration + 0.08:
		if _suelto:
			Pool.give(get_parent(), &"marca", self, IDLE)
		else:
			queue_free()

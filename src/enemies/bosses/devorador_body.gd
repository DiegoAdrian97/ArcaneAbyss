class_name DevoradorBody
extends Node3D
## Cuerpo del Devorador: corazón oscuro con anillos de fragmentos, costillas, fauces, corona y cuatro miembros vivos.
## Las mallas se generan una sola vez y se comparten.

## Piel: casi negra, con vetas de estrellas que corren y el borde encendido. `sway` la hace ondular.
const HIDE := "shader_type spatial;
render_mode cull_disabled;
uniform vec3 edge : source_color = vec3(0.55, 0.25, 1.0);
uniform float fury = 0.0;
uniform float sway = 0.0;
varying vec3 p;
float h(vec3 v) { return fract(sin(dot(v, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void vertex() {
	p = VERTEX;
	VERTEX += vec3(sin(TIME * 1.7 + UV.y * 5.0), 0.0, cos(TIME * 1.3 + UV.y * 4.0)) * sway * UV.y * UV.y;
}
void fragment() {
	vec3 cell = floor(vec3(p.x * 14.0, p.y * 3.0 - TIME * 2.0, p.z * 14.0));
	float star = step(0.975, h(cell));
	float vein = smoothstep(0.93, 1.0, sin(p.y * 7.0 + sin(p.x * 9.0 + p.z * 7.0) * 2.0 - TIME * 1.4));
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	vec3 glow = mix(edge, vec3(1.0, 0.2, 0.15), fury);
	ALBEDO = vec3(0.025, 0.015, 0.05);
	ROUGHNESS = 0.35;
	METALLIC = 0.4;
	EMISSION = glow * (rim * 2.4 + vein * (0.5 + fury)) + vec3(0.8, 0.85, 1.0) * star * 3.0;
}"
## Corazón: agujero negro con un borde que late y remolina.
const HEART := "shader_type spatial;
render_mode unshaded;
uniform vec3 edge : source_color = vec3(0.75, 0.4, 1.0);
uniform float fury = 0.0;
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float beat = 0.75 + 0.25 * sin(TIME * (3.0 + fury * 5.0));
	float swirl = smoothstep(0.6, 1.0, sin(atan(NORMAL.y, NORMAL.x) * 5.0 + rim * 14.0 - TIME * 3.0));
	ALBEDO = mix(edge, vec3(1.0, 0.45, 0.2), fury) * (rim * 5.0 * beat + swirl * rim * 3.0);
}"
const CENTRE := Vector3(0, 2.7, 0)

static var _cache: Dictionary = {}

var hide_mat: ShaderMaterial
var tail_mat: ShaderMaterial
var heart_mat: ShaderMaterial
var heart: MeshInstance3D
var rings: Array[MultiMeshInstance3D] = []
var ribs: Array[Node3D] = []
var jaws: Array[Node3D] = []
var limbs: Array[Node3D] = []
var halo: Node3D
var phase := 1
var _t := 0.0
var _dead := -1.0

func _init() -> void:
	name = "cuerpo_devorador"
	hide_mat = EnemyFx.material(HIDE)
	tail_mat = EnemyFx.material(HIDE)
	tail_mat.set_shader_parameter(&"sway", 0.45)
	heart_mat = EnemyFx.material(HEART)
	heart = _mesh(self, _blob(), heart_mat, CENTRE)
	# Columna y cola: flota sobre su propia estela.
	_mesh(self, _tube(&"cola", [Vector3(0, 2.6, 0.5), Vector3(0, 1.9, 1.0), Vector3(0, 1.0, 0.7), Vector3(0.3, 0.25, 1.3)], 0.5, 0.02), tail_mat)
	_mesh(self, _tube(&"lomo", [Vector3(0, 1.9, 0.9), Vector3(0, 3.2, 0.9), Vector3(0, 3.9, 0.45), Vector3(0, 4.2, -0.2)], 0.42, 0.2), hide_mat)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var rib := _pivot(self, Vector3(side * 0.12, 3.55 - i * 0.45, 0.65))
			var reach := 1.3 - absf(i - 1.2) * 0.16
			_mesh(rib, _tube(StringName("costilla%d" % i), [Vector3.ZERO, Vector3(reach, 0.15, -0.15), Vector3(reach * 1.05, -0.1, -1.0), Vector3(reach * 0.35, -0.25, -1.45)], 0.13, 0.01), hide_mat)
			rib.scale.x = side
			ribs.append(rib)
		# Brazos largos con tres garras.
		var arm := _pivot(self, Vector3(side * 0.95, 3.6, 0.3))
		_mesh(arm, _tube(&"brazo", [Vector3.ZERO, Vector3(1.2, 0.35, 0.1), Vector3(1.75, -0.9, -0.4), Vector3(1.45, -2.0, -1.2)], 0.36, 0.14), hide_mat)
		for c in 3:
			var claw := _pivot(arm, Vector3(1.45, -2.0, -1.2))
			claw.rotation.y = (c - 1) * 0.5
			_mesh(claw, _tube(&"garra", [Vector3.ZERO, Vector3(0.05, -0.35, -0.3), Vector3(-0.1, -0.7, -0.35), Vector3(-0.35, -0.9, -0.2)], 0.12, 0.005), hide_mat)
		arm.scale.x = side
		limbs.append(arm)
		var tendril := _pivot(self, Vector3(side * 0.5, 2.1, 0.55))
		_mesh(tendril, _tube(&"zarcillo", [Vector3.ZERO, Vector3(0.9, -0.4, 0.5), Vector3(1.3, -1.3, 0.3), Vector3(1.0, -2.0, -0.3)], 0.24, 0.01), tail_mat)
		tendril.scale.x = side
		limbs.append(tendril)
		# Cuernos de la corona.
		var horn := _pivot(self, Vector3(side * 0.28, 4.15, -0.15))
		_mesh(horn, _tube(&"cuerno", [Vector3.ZERO, Vector3(0.65, 0.3, 0.1), Vector3(0.95, 1.0, -0.15), Vector3(0.6, 1.55, -0.55)], 0.2, 0.005), hide_mat)
		horn.scale.x = side
	# Cabeza y fauces: dos mandíbulas con colmillos.
	var skull := _mesh(self, _blob(), hide_mat, Vector3(0, 4.15, -0.25))
	skull.scale = Vector3(0.48, 0.34, 0.55)
	for up: float in [1.0, -1.0]:
		var jaw := _pivot(self, Vector3(0, 4.1 - (0.0 if up > 0.0 else 0.15), -0.45))
		_mesh(jaw, _tube(StringName("mandibula%d" % int(up)), [Vector3(-0.42, 0, 0), Vector3(-0.35, -up * 0.05, -0.75), Vector3(0.35, -up * 0.05, -0.75), Vector3(0.42, 0, 0)], 0.11, 0.11), hide_mat)
		for i in 7:
			var k := (i - 3) / 3.0
			var fang := _mesh(jaw, _fang(), BossKit.glow(Color(0.8, 0.7, 1.0)), Vector3(k * 0.34, -up * 0.2, -0.55 + k * k * 0.25))
			fang.rotation.x = PI if up > 0.0 else 0.0
		jaws.append(jaw)
	for side: float in [-1.0, 1.0]:
		var eye := _mesh(self, _blob(), BossKit.glow(Color(1.0, 0.75, 0.35)), Vector3(side * 0.22, 4.32, -0.72))
		eye.scale = Vector3(0.09, 0.045, 0.06)
	# Anillos de fragmentos alrededor del corazón, y el gran halo de la espalda.
	rings.append(_ring(1.25, 16, 0.34))
	rings.append(_ring(1.75, 24, 0.24))
	halo = _pivot(self, CENTRE + Vector3(0, 0, 0.9))
	halo.rotation.x = PI * 0.5
	var outer := _ring(2.7, 34, 0.42)
	remove_child(outer)
	halo.add_child(outer)
	outer.position = Vector3.ZERO
	rings.append(outer)
	_pose_phase()

func set_overlay(m: Material) -> void:
	for n: Node in find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_overlay = m

func set_phase(p: int) -> void:
	if p == 1:
		_dead = -1.0
		visible = true
	phase = p
	_pose_phase()

## Cada fase lo abre más: segundo anillo, halo y costillas desplegadas, y al final el corazón en furia.
func _pose_phase() -> void:
	rings[1].visible = phase >= 2
	halo.visible = phase >= 3
	var fury := 1.0 if phase >= 4 else 0.0
	for m: ShaderMaterial in [hide_mat, tail_mat, heart_mat]:
		m.set_shader_parameter(&"fury", fury)
	for i in ribs.size():
		var open := 0.0 if phase < 3 else 0.75
		ribs[i].rotation.y = -open if ribs[i].scale.x > 0.0 else open
	heart.scale = Vector3.ONE * (0.55 + 0.09 * (phase - 1))

func enter() -> void:
	set_phase(1)
	if not is_inside_tree():
		return
	scale = Vector3.ONE * 0.05
	position.y = 3.0
	var t := create_tween()
	t.tween_property(self, ^"scale", Vector3.ONE, 1.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(self, ^"position:y", 0.0, 2.0).set_trans(Tween.TRANS_SINE)

## Se derrumba sobre su propio corazón y estalla.
func die() -> void:
	_dead = 0.0
	if not is_inside_tree():
		return
	for n: Node3D in ribs + limbs + jaws:
		var away := (n.position - CENTRE) * 0.6 + n.position
		var t := n.create_tween()
		t.tween_property(n, ^"position", away, 0.7).set_ease(Tween.EASE_OUT)
		t.tween_property(n, ^"position", CENTRE, 0.9).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(n, ^"scale", n.scale * 0.02, 0.9)
	var end := create_tween()
	end.tween_property(heart, ^"scale", Vector3.ONE * 1.8, 1.6)
	end.tween_property(heart, ^"scale", Vector3.ONE * 0.01, 0.25)
	end.tween_callback(func() -> void:
		EnemyFx.burst(get_parent(), global_position + CENTRE, Color(0.75, 0.45, 1.0), 120, 14.0)
		EventBus.screen_flash.emit(Color(0.8, 0.6, 1.0), 0.7)
		visible = false)

func _process(delta: float) -> void:
	_t += delta * (1.0 + 0.35 * (phase - 1))
	var dying := _dead >= 0.0
	for i in rings.size():
		rings[i].rotate_y(delta * (0.5 + 0.35 * i + (6.0 if dying else 0.0)) * (-1.0 if i % 2 else 1.0))
	if dying:
		return
	rings[0].rotation.z = sin(_t * 0.5) * 0.5
	rings[1].rotation.x = 0.9 + sin(_t * 0.35) * 0.3
	for i in limbs.size():
		limbs[i].rotation.z = sin(_t * 1.4 + i * 1.7) * 0.16
		limbs[i].rotation.x = sin(_t * 0.9 + i) * 0.13
	var gape := 0.12 + 0.1 * sin(_t * 2.1) + (0.35 if phase >= 4 else 0.0)
	jaws[0].rotation.x = gape * 0.5
	jaws[1].rotation.x = -gape

# --- Mallas ---

func _pivot(parent: Node3D, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	return n

static func _mesh(parent: Node3D, mesh: Mesh, material: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.position = at
	parent.add_child(mi)
	return mi

## Esfera deforme.
static func _blob() -> ArrayMesh:
	if not _cache.has(&"bulto"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var v := func(i: int, j: int) -> Vector3:
			var a := TAU * (i % 24) / 24.0
			var b := PI * j / 14.0
			var dir := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
			return dir * (1.0 + 0.16 * sin(dir.x * 7.0) * sin(dir.y * 5.0 + 1.0) * sin(dir.z * 6.0 + 2.0))
		for i in 24:
			for j in 14:
				for q: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
					st.add_vertex(v.call(q[0], q[1]))
		st.generate_normals()
		_cache[&"bulto"] = st.commit()
	return _cache[&"bulto"]

## Tubo anillado que se afina por una curva de cuatro puntos (Bézier). UV.y corre de la base a la punta.
static func _tube(key: StringName, pts: Array, r0: float, r1: float) -> ArrayMesh:
	if not _cache.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var segs := 16
		var sides := 8
		var loops: Array = []
		for s in segs + 1:
			var t := float(s) / segs
			var at: Vector3 = (pts[0] as Vector3).bezier_interpolate(pts[1], pts[2], pts[3], t)
			var fwd: Vector3 = (pts[0] as Vector3).bezier_derivative(pts[1], pts[2], pts[3], clampf(t, 0.01, 0.99)).normalized()
			var side := fwd.cross(Vector3.UP if absf(fwd.y) < 0.95 else Vector3.RIGHT).normalized()
			var other := side.cross(fwd)
			var r := lerpf(r0, r1, t) * (1.0 + 0.18 * sin(t * 34.0))
			var loop: Array = []
			for k in sides:
				var a := TAU * k / sides
				loop.append(at + (side * cos(a) + other * sin(a)) * r)
			loops.append(loop)
		for s in segs:
			for k in sides:
				for q: Array in [[s, k], [s + 1, k], [s + 1, k + 1], [s, k], [s + 1, k + 1], [s, k + 1]]:
					st.set_uv(Vector2(float(q[1]) / sides, float(q[0]) / segs))
					st.add_vertex(loops[q[0]][int(q[1]) % sides])
		st.generate_normals()
		_cache[key] = st.commit()
	return _cache[key]

static func _fang() -> Mesh:
	if not _cache.has(&"colmillo"):
		var m := CylinderMesh.new()
		m.bottom_radius = 0.07
		m.top_radius = 0.0
		m.height = 0.42
		m.radial_segments = 5
		m.rings = 1
		_cache[&"colmillo"] = m
	return _cache[&"colmillo"]

## Fragmento afilado e irregular.
static func _shard() -> ArrayMesh:
	if not _cache.has(&"astilla"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var top := Vector3(0.1, 1.0, 0.0)
		var bottom := Vector3(-0.15, -0.7, 0.05)
		var belt: Array[Vector3] = [Vector3(0.38, 0.1, 0), Vector3(0, -0.1, 0.25), Vector3(-0.3, 0.2, 0), Vector3(0.05, 0, -0.22)]
		for i in 4:
			for v: Vector3 in [top, belt[(i + 1) % 4], belt[i], bottom, belt[i], belt[(i + 1) % 4]]:
				st.add_vertex(v)
		st.generate_normals()
		_cache[&"astilla"] = st.commit()
	return _cache[&"astilla"]

func _ring(radius: float, count: int, size: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _shard()
	mm.instance_count = count
	for i in count:
		var a := TAU * i / count
		var turn := Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, sin(i * 2.3) * 0.8) * Basis(Vector3.FORWARD, cos(i * 1.7) * 0.8)
		mm.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * size * (0.6 + 0.4 * absf(sin(i * 3.1)))),
			Vector3(cos(a) * radius, sin(i * 1.9) * 0.14, sin(a) * radius)))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = hide_mat
	n.position = CENTRE
	add_child(n)
	return n

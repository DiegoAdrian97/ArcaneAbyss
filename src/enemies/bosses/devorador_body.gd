class_name DevoradorBody
extends Node3D
## Cuerpo del Devorador: corazón oscuro con anillos de fragmentos, costillas, fauces, corona y cuatro miembros vivos.
## Las mallas se generan una sola vez y se comparten.

## Piel: casi negra, con vetas de estrellas que corren y el borde encendido. `sway` la hace ondular.
const HIDE := "shader_type spatial;
render_mode cull_disabled;
#include \"res://assets/shaders/comun.gdshaderinc\"
uniform vec3 edge : source_color = vec3(0.55, 0.25, 1.0);
uniform float fury = 0.0;
uniform float sway = 0.0;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 p;
float h(vec3 v) { return fract(sin(dot(v, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void vertex() {
	p = VERTEX;
	VERTEX += vec3(sin(TIME * 1.7 + UV.y * 5.0), 0.0, cos(TIME * 1.3 + UV.y * 4.0)) * sway * UV.y * UV.y;
}
void fragment() {
	vec2 uv = (p.zy + p.x * vec2(0.3, 0.8)) * 1.6;
	vec2 d1 = dFdx(uv), d2 = dFdy(uv);
	NORMAL = relieve_normal(NORMAL, ejes_uv(dFdx(VERTEX), dFdy(VERTEX), d1, d2, NORMAL), textureGrad(normal_tex, uv, d1, d2).rg, 0.8);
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
const RIB := "res://assets/models/bosses/costilla.glb"
const MAW := "res://assets/models/bosses/fauces.glb"

var hide_mat: ShaderMaterial
var tail_mat: ShaderMaterial
var heart_mat: ShaderMaterial
var heart: MeshInstance3D
var rings: Array[MultiMeshInstance3D] = []
var ribs: Array[Node3D] = []
var jaws: Array[Node3D] = []
var limbs: Array[Node3D] = []
var halo: Node3D
var maw: AnimationPlayer
var _bite := 3.0
var phase := 1
var _t := 0.0
var _dead := -1.0

func _init() -> void:
	name = "cuerpo_devorador"
	hide_mat = EnemyFx.material(HIDE)
	tail_mat = EnemyFx.material(HIDE)
	for skin: ShaderMaterial in [hide_mat, tail_mat]:
		skin.set_shader_parameter(&"normal_tex", load(MaterialLibrary.PBR % ["piel_bicho", "normal"]))
	tail_mat.set_shader_parameter(&"sway", 0.45)
	heart_mat = EnemyFx.material(HEART)
	heart = _mesh(self, _piece(&"corazon"), heart_mat, CENTRE)
	# Columna y cola: flota sobre su propia estela.
	_mesh(self, _piece(&"cola"), tail_mat)
	_mesh(self, _piece(&"lomo"), hide_mat)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var rib := _pivot(self, Vector3(side * 0.12, 3.55 - i * 0.45, 0.65))
			var reach := 1.3 - absf(i - 1.2) * 0.16
			var bone := _rig(rib, RIB, {&"piel": hide_mat})
			bone.scale = Vector3.ONE * (reach / 1.3)
			var beat := bone.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
			beat.get_animation(&"latir").loop_mode = Animation.LOOP_LINEAR
			beat.autoplay = &"latir"
			beat.speed_scale = 1.0 + 0.04 * i # cada una late a su tiempo
			rib.scale.x = side
			ribs.append(rib)
		# Brazos largos con tres garras.
		var arm := _pivot(self, Vector3(side * 0.95, 3.6, 0.3))
		_mesh(arm, _piece(&"brazo_dev"), hide_mat)
		for c in 3:
			var claw := _pivot(arm, Vector3(1.45, -2.0, -1.2))
			claw.rotation.y = (c - 1) * 0.5
			_mesh(claw, _piece(&"garra"), hide_mat)
		arm.scale.x = side
		limbs.append(arm)
		var tendril := _pivot(self, Vector3(side * 0.5, 2.1, 0.55))
		_mesh(tendril, _piece(&"zarcillo"), tail_mat)
		tendril.scale.x = side
		limbs.append(tendril)
		# Cuernos de la corona.
		var horn := _pivot(self, Vector3(side * 0.28, 4.15, -0.15))
		_mesh(horn, _piece(&"cuerno_dev"), hide_mat)
		horn.scale.x = side
	# Cabeza y fauces: cráneo con cuencas y dos mandíbulas con colmillos que muerden.
	var skull := _mesh(self, _piece(&"craneo_dev"), hide_mat, Vector3(0, 4.15, -0.25))
	skull.scale = Vector3(0.48, 0.34, 0.55)
	var jaws_rig := _rig(self, MAW, {&"piel": hide_mat, &"colmillo": _fang()})
	jaws_rig.position = Vector3(0, 4.1, -0.45)
	jaws.append(jaws_rig)
	maw = jaws_rig.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	maw.get_animation(&"reposo").loop_mode = Animation.LOOP_LINEAR
	maw.playback_default_blend_time = 0.2
	maw.autoplay = &"reposo"
	for side: float in [-1.0, 1.0]:
		var eye := _mesh(self, _piece(&"ojo"), BossKit.glow(Color(1.0, 0.75, 0.35)), Vector3(side * 0.22, 4.32, -0.72))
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
	if p > 1:
		bite()

func bite() -> void:
	if maw and maw.is_inside_tree():
		maw.play(&"morder")
		maw.queue(&"reposo")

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
	_bite -= delta
	if _bite <= 0.0:
		_bite = 2.2 if phase >= 4 else 4.5
		bite()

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

## Mallas hechas en Blender (tools/arte/jefes_piezas.py), con los mismos puntos de partida que el cuerpo.
static func _piece(key: StringName) -> Mesh:
	return Piezas.malla(Piezas.JEFES, key)

static func _fang() -> Material:
	var m := BossKit.glow(Color(0.8, 0.7, 1.0)).duplicate() as StandardMaterial3D
	MaterialLibrary.relieve(m, "colmillo", true)
	return m

static func _rig(parent: Node3D, path: String, materials: Dictionary) -> Node3D:
	var n := (load(path) as PackedScene).instantiate() as Node3D
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			Piezas._poner(mi, i, materials.get(MaterialLibrary._surface_name(mi.mesh, i)))
	parent.add_child(n)
	return n

func _ring(radius: float, count: int, size: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _piece(&"astilla")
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

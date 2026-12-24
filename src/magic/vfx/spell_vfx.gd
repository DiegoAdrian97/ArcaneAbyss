class_name SpellVfx
extends RefCounted
## Contrato visual de la magia. La simulación SOLO llama acá; acá no se decide daño.
## Placeholders (mallas emisivas + luz): quien haga los VFX reemplaza el cuerpo, no las firmas.
##
## Reglas del contrato:
## - Las funciones que devuelven Node3D NO lo agregan al árbol: lo agrega, mueve y libera quien llama
##   (libera con `release(node)`, que permite desvanecer). Excepciones: status_loop, overcharge_glow,
##   elemental_form y freeze_shell ya quedan como hijos del objetivo.
## - Las funciones void son efectos de un disparo: se cuelgan de `effects_root()` y se liberan solas.
## - `spec.tier` (0..6) escala tamaño, partículas y luz. El radio de juego es el que se pasa, sin escalar.

const COLORS := {
	&"fuego": Color("ff7a1a"), &"hielo": Color("4fe3ff"), &"electricidad": Color("a56bff"),
	&"oscuridad": Color("6a1fb0"), &"arcano": Color("ff2fb3"), &"gravedad": Color("3a3cff"),
	&"fisico": Color("d8d4c8")}

## Nodo donde cuelgan los efectos sueltos. Vacío = grupo "effects_root", escena actual o raíz.
static var root_override: Node

static func color_of(element: StringName) -> Color:
	return COLORS.get(element, Color.WHITE)

static func effects_root() -> Node:
	if is_instance_valid(root_override) and root_override.is_inside_tree():
		return root_override
	var tree := Engine.get_main_loop() as SceneTree
	var n := tree.get_first_node_in_group(&"effects_root")
	if n:
		return n
	return tree.current_scene if tree.current_scene else tree.root

## Libera un nodo persistente (la versión final puede desvanecer antes).
static func release(node: Node) -> void:
	if is_instance_valid(node) and not node.is_queued_for_deletion():
		node.queue_free()

static func _scale(spec: SpellSpec) -> float:
	return 1.0 + 0.12 * (spec.tier if spec else 0)

static func _color(spec: SpellSpec) -> Color:
	return color_of(spec.element) if spec else Color.WHITE

static func _mat(color: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(color, alpha)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 3.0
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _mesh(mesh: Mesh, color: Color, alpha: float = 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(color, alpha)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func _ball(radius: float, color: Color, alpha: float = 1.0) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = 12
	s.rings = 6
	return _mesh(s, color, alpha)

static func _box(size: Vector3, color: Color, alpha: float = 1.0) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mesh(b, color, alpha)

static func _disc(radius: float, color: Color, alpha: float = 0.35) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = 0.06
	c.radial_segments = 32
	c.rings = 1
	return _mesh(c, color, alpha)

static func _light(color: Color, energy: float, reach: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	return l

## Cuelga un nodo suelto en `at` y lo libera a los `seconds`.
static func _burst(node: Node3D, at: Vector3, seconds: float, grow: float = 1.0) -> Node3D:
	effects_root().add_child(node)
	node.global_position = at
	var t := node.create_tween()
	if grow != 1.0:
		t.tween_property(node, ^"scale", Vector3.ONE * grow, seconds)
	else:
		t.tween_interval(seconds)
	t.tween_callback(node.queue_free)
	return node

## Barra de `from` a `to` (nodo con hijo "bar"); beam_update la reubica.
static func _bar(color: Color, width: float) -> Node3D:
	var n := Node3D.new()
	var b := _box(Vector3(width, width, 1.0), color)
	b.name = "bar"
	b.position.z = -0.5
	n.add_child(b)
	return n

static func beam_update(node: Node3D, from: Vector3, to: Vector3) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	var d := to - from
	var length := maxf(d.length(), 0.01)
	var up := Vector3.RIGHT if absf(d.normalized().y) > 0.98 else Vector3.UP
	node.global_transform = Transform3D(Basis.looking_at(d / length, up), from)
	node.scale = Vector3(1.0, 1.0, length)

# ---------------- Lanzamiento e impacto ----------------

static func muzzle(spec: SpellSpec, parent: Node3D) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var n := _ball(0.12 * _scale(spec), _color(spec), 0.7)
	_burst(n, parent.global_position, 0.12, 1.8)

## Cuerpo del proyectil; -Z es el frente.
static func projectile(spec: SpellSpec) -> Node3D:
	var n := Node3D.new()
	n.add_child(_ball(0.16 * _scale(spec), _color(spec)))
	n.add_child(_light(_color(spec), 1.0 * _scale(spec), 3.5))
	return n

static func impact(spec: SpellSpec, pos: Vector3, _normal: Vector3 = Vector3.UP) -> void:
	_burst(_ball(0.22 * _scale(spec), _color(spec), 0.6), pos, 0.18, 2.2)

static func explosion(spec: SpellSpec, pos: Vector3, radius: float) -> void:
	var n := _ball(radius * 0.35, _color(spec), 0.45)
	n.add_child(_light(_color(spec), 3.0 * _scale(spec), radius * 2.5))
	_burst(n, pos, 0.3, 2.8)

## Destello instantáneo de rayo.
static func ray(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	var n := _bar(_color(spec), 0.07 * _scale(spec))
	_burst(n, from, 0.14)
	beam_update(n, from, to)

## Rayo sostenido (canalizado, aliento). Mover con beam_update.
static func beam(spec: SpellSpec) -> Node3D:
	return _bar(_color(spec), 0.11 * _scale(spec))

static func chain_arc(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	var n := _bar(_color(spec), 0.04 * _scale(spec))
	_burst(n, from, 0.2)
	beam_update(n, from, to)

## Hilo que va del objetivo al lanzador (absorción).
static func drain(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	var n := _bar(_color(spec).lerp(Color.WHITE, 0.4), 0.03)
	_burst(n, from, 0.25)
	beam_update(n, from, to)

# ---------------- Áreas ----------------

## Vista previa al apuntar. wall_length > 0 = muro (eje X local = largo del muro).
static func preview(spec: SpellSpec, wall_length: float = 0.0) -> Node3D:
	var n := Node3D.new()
	if wall_length > 0.0:
		n.add_child(_box(Vector3(wall_length, 0.08, 0.9), _color(spec), 0.35))
	else:
		n.add_child(_disc(maxf(spec.radius, 0.5), _color(spec), 0.2))
	return n

## Zona persistente en el suelo, radio spec.radius (o el que use quien llama escalando el nodo).
static func area(spec: SpellSpec) -> Node3D:
	var n := Node3D.new()
	n.add_child(_disc(maxf(spec.radius, 0.5), _color(spec)))
	var l := _light(_color(spec), 1.2 * _scale(spec), maxf(spec.radius, 0.5) * 2.0)
	l.position.y = 1.0
	n.add_child(l)
	return n

static func pulse(spec: SpellSpec, pos: Vector3, radius: float) -> void:
	_burst(_disc(radius * 0.3, _color(spec), 0.5), pos, 0.3, 3.3)

## Tramo de muro de `size` (x = largo, y = alto, z = grosor), pivote en la base.
static func wall_segment(spec: SpellSpec, size: Vector3) -> Node3D:
	var n := Node3D.new()
	var b := _box(size, _color(spec), 0.6)
	b.position.y = size.y * 0.5
	n.add_child(b)
	return n

## Aviso en el suelo de un golpe que cae en `seconds`.
static func telegraph(pos: Vector3, radius: float, seconds: float, color: Color) -> void:
	_burst(_disc(radius, color, 0.25), pos + Vector3.UP * 0.05, seconds)

## Lente gravitatoria / singularidad.
static func pull_lens(spec: SpellSpec, radius: float) -> Node3D:
	var n := Node3D.new()
	n.add_child(_ball(radius * 0.12, _color(spec)))
	n.add_child(_ball(radius * 0.5, _color(spec), 0.12))
	return n

# ---------------- Escudos ----------------

## Escudo orbitante, centrado en el pecho (el padre es el actor, spec.radius el radio).
static func shield(spec: SpellSpec) -> Node3D:
	var n := Node3D.new()
	n.add_child(_ball(spec.radius * 0.75, _color(spec), 0.12))
	for i in 3:
		var o := _ball(0.09 * _scale(spec), _color(spec))
		o.position = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 3.0) * spec.radius * 0.8
		n.add_child(o)
	return n

static func shield_hit(spec: SpellSpec, pos: Vector3) -> void:
	_burst(_ball(0.15, _color(spec), 0.6), pos, 0.12, 2.0)

## ratio = capacidad restante 0..1.
static func shield_strength(node: Node3D, ratio: float) -> void:
	if is_instance_valid(node):
		node.scale = Vector3.ONE * (0.8 + 0.2 * clampf(ratio, 0.0, 1.0))

static func shield_break(spec: SpellSpec, pos: Vector3) -> void:
	_burst(_ball(spec.radius * 0.6, _color(spec), 0.35), pos, 0.25, 2.0)

# ---------------- Estados ----------------

## Efecto continuo de un estado; queda como hijo de `target`.
static func status_loop(id: StringName, target: Node3D) -> Node3D:
	if not is_instance_valid(target):
		return null
	var def := Database.get_def(&"status", id) as StatusDefinition
	var n := _ball(0.1, def.color if def else Color.WHITE)
	n.position = Vector3(0.0, 2.0 + 0.02 * (hash(id) % 10), 0.0)
	target.add_child(n)
	return n

## Caparazón de hielo sobre un congelado; hijo de `target`.
static func freeze_shell(target: Node3D, height: float = 1.8) -> Node3D:
	if not is_instance_valid(target):
		return null
	var n := _box(Vector3(height * 0.55, height, height * 0.55), color_of(&"hielo"), 0.3)
	n.position.y = height * 0.5
	target.add_child(n)
	return n

static func shatter(pos: Vector3) -> void:
	_burst(_ball(0.6, color_of(&"hielo"), 0.5), pos, 0.25, 2.0)

static func death(element: StringName, pos: Vector3) -> void:
	_burst(_ball(0.4, color_of(element), 0.4), pos + Vector3.UP, 0.4, 2.0)

static func heal_burst(pos: Vector3, color: Color = Color("60e080")) -> void:
	_burst(_ball(0.3, color, 0.3), pos, 0.3, 2.0)

## Desplazamiento instantáneo (teletransporte, salvación).
static func blink(from: Vector3, to: Vector3, color: Color) -> void:
	chain_blink(from, color)
	chain_blink(to, color)

static func chain_blink(at: Vector3, color: Color) -> void:
	_burst(_ball(0.5, color, 0.35), at + Vector3.UP, 0.25, 0.1)

## Aura sostenida (espinas, ráfagas de set).
static func aura(color: Color, radius: float) -> Node3D:
	var n := Node3D.new()
	n.add_child(_disc(radius, color, 0.18))
	return n

# ---------------- Sobrecarga, invocaciones y definitivas ----------------

## Brillo de carga en la mano; hijo de `parent`. overcharge_update(node, 0..1).
static func overcharge_glow(spec: SpellSpec, parent: Node3D) -> Node3D:
	if not is_instance_valid(parent):
		return null
	var n := Node3D.new()
	n.add_child(_ball(0.08 * _scale(spec), _color(spec), 0.8))
	n.add_child(_light(_color(spec), 1.0, 2.5))
	parent.add_child(n)
	return n

static func overcharge_update(node: Node3D, ratio: float) -> void:
	if is_instance_valid(node):
		node.scale = Vector3.ONE * (0.4 + 1.4 * clampf(ratio, 0.0, 1.0))

## Aparición de una invocación.
static func summon(element: StringName, pos: Vector3) -> void:
	_burst(_disc(0.8, color_of(element), 0.5), pos + Vector3.UP * 0.05, 0.5, 1.5)

## Cuerpo de un ánima aliada (pivote en la base).
static func anima(color: Color) -> Node3D:
	var n := Node3D.new()
	var b := _ball(0.28, color, 0.55)
	b.position.y = 1.0
	n.add_child(b)
	var t := _ball(0.16, color, 0.3)
	t.position.y = 0.6
	n.add_child(t)
	return n

## Dragón espectral (usado si no existe assets/models/chars/dragon.tscn). Frente = -Z.
static func dragon_body(element: StringName) -> Node3D:
	var n := Node3D.new()
	var c := color_of(element)
	n.add_child(_box(Vector3(0.8, 0.8, 3.0), c, 0.6))
	n.add_child(_box(Vector3(5.0, 0.1, 1.2), c, 0.4))
	var head := _ball(0.55, c, 0.8)
	head.position = Vector3(0.0, 0.3, -2.0)
	n.add_child(head)
	n.add_child(_light(c, 4.0, 12.0))
	return n

## Aviso/estallido de activación de una definitiva.
static func ultimate_cast(element: StringName, pos: Vector3) -> void:
	var n := _ball(1.2, color_of(element), 0.35)
	n.add_child(_light(color_of(element), 6.0, 14.0))
	_burst(n, pos + Vector3.UP, 0.5, 4.0)

static func meteor(spec: SpellSpec) -> Node3D:
	var n := Node3D.new()
	n.add_child(_ball(0.9, _color(spec)))
	n.add_child(_light(_color(spec), 4.0, 10.0))
	return n

## Transformación elemental: aura que envuelve al actor; hijo de `target`.
static func elemental_form(element: StringName, target: Node3D) -> Node3D:
	if not is_instance_valid(target):
		return null
	var n := Node3D.new()
	var b := _ball(0.9, color_of(element), 0.18)
	b.position.y = 1.0
	n.add_child(b)
	for x: float in [-0.9, 0.9]:
		var w := _box(Vector3(1.0, 0.08, 0.5), color_of(element), 0.6)
		w.position = Vector3(x, 1.4, 0.3)
		n.add_child(w)
	n.add_child(_light(color_of(element), 2.5, 8.0))
	target.add_child(n)
	return n

## Techo de tormenta centrado en el nodo, radio `radius`.
static func storm(element: StringName, radius: float) -> Node3D:
	var n := Node3D.new()
	var sky := _disc(radius, color_of(element).darkened(0.6), 0.25)
	sky.position.y = 11.0
	n.add_child(sky)
	n.add_child(_disc(radius, color_of(element), 0.08))
	return n

static func storm_strike(element: StringName, pos: Vector3) -> void:
	var n := _bar(color_of(element), 0.3)
	_burst(n, pos + Vector3.UP * 11.0, 0.2)
	beam_update(n, pos + Vector3.UP * 11.0, pos)
	_burst(_ball(0.8, color_of(element), 0.4), pos, 0.2, 2.0)

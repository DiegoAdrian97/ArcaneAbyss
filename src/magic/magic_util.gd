class_name MagicUtil
extends RefCounted
## Consultas compartidas por las piezas de magia (bando, objetivos, mundo, sonido).

const BODY_RADIUS := 0.45
const BODY_HEIGHT := 1.8
const WORLD_MASK := 1

static var _ray := PhysicsRayQueryParameters3D.new()
static var _shape_query := PhysicsShapeQueryParameters3D.new()
static var _sphere := SphereShape3D.new()

static func tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree

static func hostile(a: Combatant.Faction, b: Combatant.Faction) -> bool:
	return (a == Combatant.Faction.PLAYER and b == Combatant.Faction.ENEMY) \
		or (a == Combatant.Faction.ENEMY and b == Combatant.Faction.PLAYER)

## Sin caché: con pocas decenas de actores, iterar el grupo es más barato que invalidarla bien.
static func can_hit(a: Combatant,b: Combatant) -> bool:
	if not is_instance_valid(a) or not is_instance_valid(b) or a==b:
		return false
	if Coop.duel.isolated(a,b):
		return false
	return hostile(a.faction,b.faction) or Coop.duel.allowed(a,b)

static func can_support(a: Combatant,b: Combatant) -> bool:
	if not is_instance_valid(b):
		return false
	if not is_instance_valid(a):
		return not Coop.duel.fighting(Coop.duel.id_of(b))
	return a==b or (a.faction==b.faction and not Coop.duel.fighting(Coop.duel.id_of(a)) and not Coop.duel.fighting(Coop.duel.id_of(b)))

static func combatants() -> Array[Node]:
	return tree().get_nodes_in_group(&"combatants")

static func radius_of(c: Combatant) -> float:
	var b := c.body()
	return float(b.get_meta(&"hit_radius", BODY_RADIUS)) if b else BODY_RADIUS

## Enemigos vivos de `faction` a `radius` de `at` (distancia en planta), del más cercano al más lejano.
static func hostiles(faction: Combatant.Faction, at: Vector3, radius: float, source: Combatant = null) -> Array[Combatant]:
	return _around(faction, at, radius, true,source)

## Aliados vivos (mismo bando) a `radius` de `at`.
static func allies(faction: Combatant.Faction, at: Vector3, radius: float, source: Combatant = null) -> Array[Combatant]:
	return _around(faction, at, radius, false,source)

static func _around(faction: Combatant.Faction, at: Vector3, radius: float, foes: bool, source: Combatant = null) -> Array[Combatant]:
	var out: Array[Combatant] = []
	for c: Combatant in combatants():
		if not is_instance_valid(c) or c.dead or not c.is_inside_tree():
			continue
		if (can_hit(source,c) if source else hostile(faction,c.faction)) if foes else (c.faction==faction and can_support(source,c)):
			var p := c.world_position()
			if Vector2(p.x - at.x, p.z - at.z).length() <= radius + radius_of(c) and absf(p.y + 1.0 - at.y) <= radius + BODY_HEIGHT:
				out.append(c)
	out.sort_custom(func(a: Combatant, b: Combatant) -> bool:
		return a.world_position().distance_squared_to(at) < b.world_position().distance_squared_to(at))
	return out

## Fracción 0..1 del segmento donde toca la cápsula del combatiente; -1 si no la toca.
static func segment_hit(c: Combatant, from: Vector3, to: Vector3, radius: float) -> float:
	var base := c.world_position()
	var r := radius_of(c)
	# Descartar cápsulas fuera del barrido antes de reservar el par de puntos.
	var margin := r + radius + 0.0001
	if base.x < minf(from.x,to.x)-margin or base.x > maxf(from.x,to.x)+margin or base.z < minf(from.z,to.z)-margin or base.z > maxf(from.z,to.z)+margin:
		return -1.0
	var pts := Geometry3D.get_closest_points_between_segments(from, to,
		base + Vector3.UP * r, base + Vector3.UP * maxf(r, BODY_HEIGHT - r))
	if pts[0].distance_to(pts[1]) > r + radius:
		return -1.0
	var length := from.distance_to(to)
	return from.distance_to(pts[0]) / length if length > 0.0001 else 0.0

## Impacto contra el mundo estático: {} o {position, normal}.
static func world_ray(node: Node3D, from: Vector3, to: Vector3) -> Dictionary:
	if not node.is_inside_tree() or from.is_equal_approx(to):
		return {}
	_ray.from = from
	_ray.to = to
	_ray.collision_mask = WORLD_MASK
	return node.get_world_3d().direct_space_state.intersect_ray(_ray)

## Punto del suelo apuntado, a no más de `reach` en planta desde `feet`.
static func aim_ground(node: Node3D, feet: Vector3, origin: Vector3, dir: Vector3, reach: float) -> Vector3:
	var d := dir.normalized()
	var p: Vector3
	var hit := world_ray(node, origin, origin + d * reach * 1.5)
	if not hit.is_empty():
		p = hit.position
	elif d.y < -0.01:
		p = origin + d * ((feet.y - origin.y) / d.y)
	else:
		p = origin + d * reach
	var flat := Vector2(p.x - feet.x, p.z - feet.z).limit_length(reach)
	p = Vector3(feet.x + flat.x, p.y, feet.z + flat.y)
	return ground(node, p, feet.y)

## Cuánto baja lo que deja un hechizo: si chocó, cae al pie del golpe; si se apagó en el aire, solo si ya rozaba el piso.
const FALL_HIT := 2.2
const FALL_AIR := 0.6

## Piso bajo `p` a no más de `reach`, o {} si está en el aire.
static func floor_under(node: Node3D, p: Vector3, reach: float) -> Dictionary:
	return world_ray(node, p + Vector3.UP * 0.3, p + Vector3.DOWN * reach)

static func ground(node: Node3D, p: Vector3, fallback_y: float) -> Vector3:
	var hit := world_ray(node, p + Vector3.UP * 2.0, p + Vector3.DOWN * 30.0)
	return Vector3(p.x, hit.position.y if not hit.is_empty() else fallback_y, p.z)

## Potencia base del portador (la misma escala que un hechizo simple).
static func power(c: Combatant) -> float:
	return Formulas.BASE_POWER * (1.0 + c.stats.get_stat(&"poder_magico") / 100.0)

## Desplaza cuerpos que la magia puede mover ella misma (muñecos, ánimas, o quien implemente magic_push).
## Los enemigos reaccionan al estado `atraido` y al knockback del golpe.
static func push(c: Combatant, offset: Vector3) -> void:
	var b := c.body()
	if b == null or c.boss:
		return
	if b.has_method(&"magic_push"):
		b.call(&"magic_push", offset)
	elif b.has_meta(&"magic_movable"):
		b.global_position += offset

static func pull_to(c: Combatant, point: Vector3, step: float) -> void:
	var d := point - c.world_position()
	d.y = 0.0
	if d.length() > 0.8:
		push(c, d.normalized() * minf(step, d.length() - 0.8))

## Empuja cuerpos rígidos livianos hacia (o desde) un punto.
static func pull_bodies(node: Node3D, at: Vector3, radius: float, impulse: float) -> void:
	if not node.is_inside_tree():
		return
	_sphere.radius = radius
	_shape_query.shape = _sphere
	_shape_query.transform = Transform3D(Basis.IDENTITY, at)
	_shape_query.collision_mask = 1 | (1 << 6)
	for found: Dictionary in node.get_world_3d().direct_space_state.intersect_shape(_shape_query, 16):
		var body := found.collider as RigidBody3D
		if body and body.mass <= 20.0:
			body.apply_central_impulse((at - body.global_position).normalized() * impulse)

static func sfx(id: String, pos: Variant = null, db: float = 0.0) -> void:
	var audio := tree().root.get_node_or_null(^"AudioService")
	if audio:
		audio.call(&"play", StringName(id), pos, 0.06, db)

static func loop_sfx(id: String, parent: Node) -> void:
	var audio := tree().root.get_node_or_null(^"AudioService")
	if audio:
		audio.call(&"loop", StringName(id), parent)

static func shake(strength: float, seconds: float) -> void:
	EventBus.screen_shake.emit(strength, seconds)

static func copy_spec(s: SpellSpec) -> SpellSpec:
	var out := SpellSpec.new()
	for p: Dictionary in s.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var v: Variant = s.get(p.name)
			out.set(p.name, v.duplicate(true) if v is Array else v)
	return out

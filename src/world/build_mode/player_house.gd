class_name PlayerHouse
extends Node3D
## Parcela del jugador: piezas colocadas (CharacterState.house), validación, costo y deshacer.
## Las posiciones son locales: centro de la huella, en la base. Los pisos son planos (no ocupan alto).

const HALF := 8.0
const HEIGHT := 8.0
const EPS := 0.01
const XP_PER_PIECE := 5

## Crea baúl, banco de hechizos, cama y lugares de decoración.
@export var furnished: bool = true

var nodes: Array[Node3D] = []
var _undo: Array[Dictionary] = []
const Batcher := preload("res://src/world/build/batcher.gd")
var _batches: Node3D
var _scenes := {}
var _batched: Array[MeshInstance3D] = []
var _dirty := false

func _ready() -> void:
	add_to_group(&"casa")
	_batches = Node3D.new()
	_batches.name = "LotesCasa"
	add_child(_batches)
	if furnished:
		_furnish()
	for e: Dictionary in entries():
		nodes.append(_instance(e))
	_refresh_batches()

func _queue_rebuild() -> void:
	if not _dirty:
		_dirty = true
		_refresh_batches.call_deferred()

func _refresh_batches() -> void:
	_dirty = false
	if is_inside_tree() and not is_queued_for_deletion():
		var old := get_node_or_null(Oclusores.NOMBRE)
		if old != null:
			old.free()
		Oclusores.vestir(self)
		Batcher.rebuild(_batches, nodes, _batched)

func _furnish() -> void:
	var list: Array = [[Stash.new(), Vector3(-6.5, 0, -6.5), "baul"], [CraftStation.new(), Vector3(-4.0, 0, -6.8), "banco"],
		[Bed.new(), Vector3(6.5, 0, -6.0), "cama"], [DecoSpot.new(), Vector3(-7.0, 0, 6.5), "deco_1"],
		[DecoSpot.new(), Vector3(7.0, 0, 6.5), "deco_2"]]
	(list[1][0] as CraftStation).kind = "banco_hechizos"
	for f: Array in list:
		var n := f[0] as Interactable
		n.uid = StringName("casa/" + f[2])
		n.position = f[1]
		add_child(n)

func entries() -> Array:
	return GameSession.character.house.get_or_add(&"pieces", [])

static func definition(id: Variant) -> BuildPieceDefinition:
	return Database.get_def(&"piece", StringName(id)) as BuildPieceDefinition

static func is_floor(def: BuildPieceDefinition) -> bool:
	return not def.needs_support

static func footprint(def: BuildPieceDefinition, rot: int) -> Vector3:
	var s := Vector3(def.size)
	if rot % 2 != 0:
		s = Vector3(s.z, s.y, s.x)
	if is_floor(def):
		s.y = 0.0
	return s

## Grilla de 1 m (0,5 m en vertical) alineando las caras de la pieza.
static func snap(def: BuildPieceDefinition, pos: Vector3, rot: int) -> Vector3:
	var s := footprint(def, rot)
	return Vector3(roundf(pos.x - s.x * 0.5) + s.x * 0.5, maxf(0.0, roundf(pos.y * 2.0) / 2.0),
		roundf(pos.z - s.z * 0.5) + s.z * 0.5)

static func bounds(def: BuildPieceDefinition, pos: Vector3, rot: int) -> AABB:
	var s := footprint(def, rot)
	return AABB(pos - Vector3(s.x * 0.5, 0, s.z * 0.5), s)

func contains(local: Vector3) -> bool:
	return absf(local.x) <= HALF and absf(local.z) <= HALF

static func _xz_overlap(a: AABB, b: AABB) -> bool:
	return a.position.x < b.end.x - EPS and b.position.x < a.end.x - EPS \
		and a.position.z < b.end.z - EPS and b.position.z < a.end.z - EPS

func _bounds_of(e: Dictionary) -> AABB:
	return bounds(definition(e.id), JsonUtil.vec3(e.pos), int(e.rot))

func _supported(box: AABB, list: Array) -> bool:
	if box.position.y <= EPS:
		return true
	for e: Dictionary in list:
		if definition(e.id) == null:
			continue
		var other := _bounds_of(e)
		if absf(other.end.y - box.position.y) <= EPS and _xz_overlap(box, other):
			return true
	return false

## "" ok | no_existe nivel_oficio fuera ocupado sin_apoyo recursos
func can_place(id: StringName, pos: Vector3, rot: int, check_cost: bool = true) -> StringName:
	var def := definition(id)
	if def == null or (rot != 0 and not def.rotatable):
		return &"no_existe"
	if CraftingService.profession_level(&"construccion") < def.level_req:
		return &"nivel_oficio"
	var box := bounds(def, pos, rot)
	if box.position.x < -HALF - EPS or box.end.x > HALF + EPS or box.position.z < -HALF - EPS \
			or box.end.z > HALF + EPS or box.position.y < -EPS or box.end.y > HEIGHT:
		return &"fuera"
	for e: Dictionary in entries():
		var other_def := definition(e.id)
		if other_def == null:
			continue
		var other := _bounds_of(e)
		if is_floor(def) != is_floor(other_def):
			continue
		if _xz_overlap(box, other) and (absf(box.position.y - other.position.y) < EPS if is_floor(def) \
				else box.position.y < other.end.y - EPS and other.position.y < box.end.y - EPS):
			return &"ocupado"
	if _hits_world(box):
		return &"ocupado"
	if def.needs_support and not _supported(box, entries()):
		return &"sin_apoyo"
	if check_cost and not GameSession.can_afford(CraftingService.effective_cost(def.cost, &"construccion")):
		return &"recursos"
	return &""

## Choque con el mundo y los muebles fijos (las piezas van en la capa 10).
func _hits_world(box: AABB) -> bool:
	if not is_inside_tree() or box.size.y <= 0.0:
		return false
	var shape := BoxShape3D.new()
	shape.size = (box.size - Vector3(0.1, 0.3, 0.1)).maxf(0.05)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.collision_mask = 1
	q.transform = Transform3D(global_basis, to_global(box.get_center() + Vector3(0, 0.1, 0)))
	return not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func place(id: StringName, pos: Vector3, rot: int) -> StringName:
	var err := can_place(id, pos, rot)
	if err != &"":
		return err
	var def := definition(id)
	var cost := CraftingService.effective_cost(def.cost, &"construccion")
	GameSession.spend_resources(cost)
	var e := {&"id": String(id), &"pos": [pos.x, pos.y, pos.z], &"rot": rot, &"cost": cost}
	_add(e)
	CraftingService.add_profession_xp(&"construccion", XP_PER_PIECE)
	QuestService.notify(&"craft", id)
	_undo.append({"placed": true, "entry": e})
	return &""

func piece_at(local: Vector3) -> int:
	var list := entries()
	var floor_hit := -1
	for i in range(list.size() - 1, -1, -1):
		if definition(list[i].id) == null:
			continue
		var box := _bounds_of(list[i]).grow(0.05)
		if box.has_point(local):
			if not is_floor(definition(list[i].id)):
				return i
			floor_hit = i
	return floor_hit

## Quita y devuelve los materiales. No deja piezas flotando.
func remove(i: int, record: bool = true) -> StringName:
	var list := entries()
	if i < 0 or i >= list.size():
		return &"no_existe"
	var rest := list.duplicate()
	rest.remove_at(i)
	for other: Dictionary in rest:
		var d := definition(other.id)
		if d and d.needs_support and _supported(_bounds_of(other), list) and not _supported(_bounds_of(other), rest):
			return &"sostiene"
	var e: Dictionary = list[i]
	list.remove_at(i)
	nodes[i].hide()
	nodes[i].queue_free()
	nodes.remove_at(i)
	_queue_rebuild()
	var cost: Dictionary = e.get(&"cost", {})
	for id: Variant in cost:
		GameSession.add_resource(StringName(id), int(cost[id]), true)
	if record:
		_undo.append({"placed": false, "entry": e})
	return &""

func undo() -> bool:
	if _undo.is_empty():
		return false
	var op: Dictionary = _undo.pop_back()
	var e: Dictionary = op.entry
	if op.placed:
		var i := entries().find(e)
		return i >= 0 and remove(i, false) == &""
	if not GameSession.spend_resources(e.get(&"cost", {})):
		return false
	_add(e)
	return true

func _add(e: Dictionary) -> void:
	entries().append(e)
	nodes.append(_instance(e))
	_queue_rebuild()

static func visual(def: BuildPieceDefinition, scenes: Dictionary = {}) -> Node3D:
	var s := Vector3(def.size)
	if is_floor(def):
		s.y = 0.08
	elif def.category == &"estructura" and s.z == 1.0 and s.y > 1.0:
		s.z = 0.2
	var color := Color(0.5, 0.48, 0.46) if def.cost.has(&"mineral") else Color(0.45, 0.3, 0.18)
	return Props.model(def.scene_path, s, color, scenes)

func _instance(e: Dictionary) -> Node3D:
	var def := definition(e.id)
	var root := Node3D.new()
	root.position = JsonUtil.vec3(e.pos)
	root.rotation.y = int(e.rot) * PI * 0.5
	if def:
		root.add_child(visual(def, _scenes))
		var s := Vector3(def.size)
		if is_floor(def):
			s.y = 0.08
		elif def.category == &"estructura" and s.z == 1.0 and s.y > 1.0:
			s.z = 0.2
		# La puerta deja pasar: sin colisión en el vano.
		if not String(def.id).ends_with("puerta") and not String(def.id).begins_with("escalera"):
			root.add_child(Props.solid(s, 1 << 9))
		elif String(def.id).begins_with("escalera"):
			var ramp := Props.solid(Vector3(s.x, 0.2, Vector2(s.y, s.z).length()), 1 << 9)
			ramp.position.y = s.y * 0.5 - 0.1
			ramp.rotation.x = atan2(s.y, s.z)
			(ramp.get_child(0) as CollisionShape3D).position = Vector3.ZERO
			root.add_child(ramp)
		else:
			for x: float in [-1.0, 1.0]:
				var post := Props.solid(Vector3(0.35, s.y, s.z), 1 << 9)
				post.position.x = x * (s.x * 0.5 - 0.175)
				root.add_child(post)
		if def.id == &"farol" or def.id == &"fogata":
			root.add_child(Props.light(Color(1.0, 0.65, 0.3), 1.6, 7.0, Vector3(0, s.y, 0)))
		_add_function(root, def.id)
	add_child(root)
	return root

## Los muebles construidos funcionan como los del mundo.
func _add_function(root: Node3D, id: StringName) -> void:
	var n: Interactable
	if id == &"baul":
		n = Stash.new()
	elif id == &"cama":
		n = Bed.new()
	elif id in [&"forja", &"yunque", &"mesa_encantamiento", &"mesa_alquimia", &"banco_hechizos"]:
		var station := CraftStation.new()
		station.kind = "forja" if id == &"yunque" else String(id)
		n = station
	if n:
		var use := InvisibleUse.new()
		use.target = n
		use.uid = StringName("casa/%s@%d,%d" % [id, roundi(root.position.x), roundi(root.position.z)])
		use.prompt = {&"baul": "Abrir el baúl", &"cama": "Dormir"}.get(id, "Usar")
		root.add_child(use)

## Uso de un mueble construido sin duplicar su modelo ni su sólido.
class InvisibleUse:
	extends Interactable
	var target: Interactable

	func _use(player: Node) -> bool:
		return target._use(player)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE and is_instance_valid(target):
			target.free()

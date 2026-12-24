class_name QuestPlaces
extends RefCounted
## ¿Dónde se hace, dónde se entrega y quién ofrece cada misión? Fuente única para la brújula, los marcadores
## sobre la gente, el radar, el mapa y el diario.
## Un lugar es {id, name: String, node: Node3D, pos: Vector2 (x, z), poi: bool}; {} = no está en este nivel.

const UiMap := preload("res://src/ui/mapa.gd")
## Los lugares que no están en este nivel se vuelven a buscar como mucho cada tanto: recorrer el árbol cuesta.
const RETRY_SECONDS := 15.0

static var _index: Dictionary = {}
static var _level := 0
static var _scanned := -INF ## segundo del último recorrido del árbol

static func _root() -> Node3D:
	return World.current.level_root if is_instance_valid(World.current) and is_instance_valid(World.current.level_root) else null

## Lugar por id de marcador, NPC o interactuable del nivel cargado.
static func find(id: StringName) -> Dictionary:
	var root := _root()
	if root == null or id == &"":
		return {}
	var now := Time.get_ticks_msec() / 1000.0
	var hit: Dictionary = _index.get(id, {}) if _level == root.get_instance_id() else {}
	if hit.is_empty() or not is_instance_valid(hit.node):
		if _level == root.get_instance_id() and now - _scanned < RETRY_SECONDS:
			return {}
		_level = root.get_instance_id()
		_scanned = now
		_index = UiMap.places(root)
		hit = _index.get(id, {})
		if hit.is_empty():
			return {}
	return _live(id, hit)

## La posición se lee viva: los vecinos caminan.
static func _live(id: StringName, hit: Dictionary) -> Dictionary:
	var at: Vector3 = (hit.node as Node3D).global_position
	return {"id": id, "name": hit.name, "node": hit.node, "pos": Vector2(at.x, at.z), "poi": hit.poi}

## Dónde se cumple el paso actual de una misión activa.
static func objective(quest: StringName) -> Dictionary:
	var step := QuestService.current_step(quest)
	if step == null:
		return turn_in(quest) if QuestService.state(quest) == &"eleccion" else {}
	return of_step(step)

static func of_step(step: QuestStep) -> Dictionary:
	var place := find(step.marker)
	if place.is_empty() and step.type in [&"interact", &"reach"]:
		place = find(step.target)
	if place.is_empty() and step.type == &"collect":
		place = _nearest(&"interactable", func(n: Node) -> bool:
			return n is ResourceNode and StringName((n as ResourceNode).kind) == step.target and not (n as ResourceNode).depleted(),
			LootDrop.resource_name(step.target))
	if place.is_empty() and step.type in [&"kill", &"boss"]:
		var def := Database.get_def(&"enemy", step.target) as EnemyDefinition
		place = _nearest(&"enemies", func(n: Node) -> bool:
			var e := n as Enemy
			return e != null and not e.is_dead() and (e.def.id == step.target or e.def.tags.has(step.target) or (step.target == &"elite" and e.elite)),
			def.display_name if def else "Enemigos")
		if place.is_empty(): # los grupos lejanos no están cargados: sirve el lugar donde aparecen
			place = _nearest(&"spawners", func(n: Node) -> bool:
				return (n as EnemySpawner).wanted() and (step.target == &"elite" or (n as EnemySpawner).enemy_ids.any(func(id: StringName) -> bool:
					var d := Database.get_def(&"enemy", id) as EnemyDefinition
					return id == step.target or (d != null and d.tags.has(step.target)))),
				def.display_name if def else "Enemigos")
	return place

## Dónde se entrega: el último paso si lleva a alguien; si no, quien la dio.
static func turn_in(quest: StringName) -> Dictionary:
	var q := Database.get_def(&"quest", quest) as QuestDefinition
	if q == null:
		return {}
	var last := find(q.steps.back().marker) if not q.steps.is_empty() else {}
	return last if not last.is_empty() and last.node is Npc else find(q.giver)

## El paso actual es volver con alguien: ya está hecho lo difícil.
static func is_turn_in(quest: StringName) -> bool:
	if QuestService.state(quest) == &"eleccion":
		return true
	var step := QuestService.current_step(quest)
	var q := Database.get_def(&"quest", quest) as QuestDefinition
	return step != null and q != null and q.steps.size() > 1 and step == q.steps.back() and find(step.marker).get("node") is Npc

## Misiones que alguien de este nivel ofrece ahora: [{quest, place}].
static func offers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var root := _root()
	if root == null or root.has_method(&"layout_map"):
		return out # en una mazmorra no hay quien ofrezca nada
	for q: QuestDefinition in Database.all(&"quest"):
		if q.auto_start or q.giver == &"" or not QuestService.can_start(q.id):
			continue
		var place := find(q.giver)
		if not place.is_empty():
			out.append({"quest": q.id, "place": place})
	return out

static func _nearest(group: StringName, want: Callable, label: String) -> Dictionary:
	var p := GameSession.player
	var root := _root()
	if not is_instance_valid(p) or root == null:
		return {}
	var best: Node3D = null
	for n: Node in root.get_tree().get_nodes_in_group(group):
		if want.call(n) and (best == null or (n as Node3D).global_position.distance_squared_to(p.global_position) < best.global_position.distance_squared_to(p.global_position)):
			best = n
	if best == null:
		return {}
	return {"id": best.name, "name": label, "node": best, "pos": Vector2(best.global_position.x, best.global_position.z), "poi": false}

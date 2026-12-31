class_name QuestPlaces
extends RefCounted
## ¿Dónde se hace, dónde se entrega y quién ofrece cada misión? Fuente única para la brújula, los marcadores
## sobre la gente, el radar, el mapa y el diario.
## Un lugar es {id, name: String, node: Node3D, pos: Vector2 (x, z), poi: bool}; {} = no está en este nivel.

const UiMap := preload("res://src/ui/mapa.gd")
const Lugares := preload("res://src/world/mundo/lugares.gd")
## Los lugares que no están en este nivel se vuelven a buscar como mucho cada tanto: recorrer el árbol cuesta.
const RETRY_SECONDS := 15.0
const AREA := 35.0 ## Hasta dónde llega el lugar de un paso de pelea, en metros.

static var _index: Dictionary = {}
static var _level := 0
static var _scanned := -INF ## segundo del último recorrido del árbol

static func _root() -> Node3D:
	return World.current.level_root if is_instance_valid(World.current) and is_instance_valid(World.current.level_root) else null

## Llegó la región vecina: hay lugares nuevos.
static func forget() -> void:
	_scanned = -INF
	_level = 0

## Lugar por id de marcador, NPC o interactuable del nivel cargado.
static func find(id: StringName) -> Dictionary:
	var root := _root()
	if root == null or id == &"":
		return {}
	var now := Time.get_ticks_msec() / 1000.0
	var where := (World.current.continent if World.current.continent else root).get_instance_id() # en la superficie, caminar no cambia de nivel
	var hit: Dictionary = _index.get(id, {}) if _level == where else {}
	if hit.is_empty() or not is_instance_valid(hit.node):
		if _level == where and now - _scanned < RETRY_SECONDS:
			return {}
		_level = where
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

## Los sectores se arman recién al acercarse: un lugar fijo de esta región se señala igual, por sus coordenadas.
## Un vecino sin cargar se busca en la aldea (el lugar más grande) de la zona a la que manda su misión.
## shortcut: una sola aldea a menos de 400 m; si dos zonas quedan pegadas, anotar la aldea en FIJOS.
static func _far(id: StringName) -> Dictionary:
	var land := World.current.continent if is_instance_valid(World.current) else null
	if land == null or id == &"":
		return {}
	var spot := _fixed(id)
	var label: String = Lugares.TITULOS.get(String(id), "Lugar de la misión")
	var who := Database.get_def(&"npc", id) as NpcDefinition
	if spot.is_empty() and who:
		label = who.display_name
		for q: QuestDefinition in Database.all(&"quest"):
			if q.giver != id or q.steps.is_empty():
				continue
			var near := _fixed(q.steps[0].marker)
			for f: Dictionary in Mundo.FIJOS:
				if not near.is_empty() and f.b == near.b and Vector2(f.x - near.x, f.z - near.z).length() < 400.0 and (spot.is_empty() or f.r > spot.r):
					spot = f
	if spot.is_empty():
		return {}
	var at := land.get_node_or_null("Lejos_" + id) as Marker3D
	if at == null:
		at = Marker3D.new()
		at.name = "Lejos_" + id
		at.position = Vector3(spot.x, spot.y, spot.z)
		land.add_child(at)
	return _live(id, {"name": label, "node": at, "poi": false})

static func _fixed(id: StringName) -> Dictionary:
	for f: Dictionary in Mundo.FIJOS:
		if f.t == String(id) and f.b == String(GameSession.world.region):
			return f
	return {}

## Dónde se cumple el paso actual de una misión activa.
static func objective(quest: StringName) -> Dictionary:
	var step := QuestService.current_step(quest)
	if step == null:
		return turn_in(quest) if QuestService.state(quest) == &"eleccion" else {}
	var here := of_step(step)
	return here if not here.is_empty() else _way_to(quest)

## Pasos que se cumplen hablando con varias personas: quién falta (persona -> flag que deja).
const TALK_ROUNDS := {&"presentacion_orden": {&"aurelio": &"conoce_orden", &"selene": &"conoce_circulo", &"vera": &"conoce_liga"}}

static func still_to_talk(step: QuestStep, npc: StringName) -> bool:
	var who: Dictionary = TALK_ROUNDS.get(step.target, {})
	return who.has(npc) and not GameSession.flag(who[npc], false)

## La misión está en otra región: el paso que lleva para allá.
static func _way_to(quest: StringName) -> Dictionary:
	var q := Database.get_def(&"quest", quest) as QuestDefinition
	if q == null or q.region == &"" or q.region == GameSession.world.region:
		return {}
	var name: String = UiKit.REGION_NAMES.get(q.region, String(q.region).capitalize())
	return _nearest(&"interactable", func(n: Node) -> bool: return n is Portal and (n as Portal).kind == "region" and (n as Portal).target == q.region, "Camino a " + name)

## Primero lo exacto (el objeto, el enemigo, la persona) y recién si no está cargado o no existe, el lugar del paso.
static func of_step(step: QuestStep) -> Dictionary:
	if step.type in [&"kill",&"boss"] and Coop.net.local_id>1 and Coop.net.viewing and Coop.shared.expires>0:
		var nearest := {}
		for code: int in Coop.shared.latest:
			var row: Array = Coop.shared.latest[code]
			var def := Database.get_def(&"enemy",StringName(row[1])) as EnemyDefinition
			if not def or not (def.id==step.target or def.archetype==step.target or def.tags.has(step.target)):
				continue
			var node: Node3D = Coop.shared.replicas.get(code)
			if node and (nearest.is_empty() or node.global_position.distance_to(GameSession.player.global_position)<(nearest.node as Node3D).global_position.distance_to(GameSession.player.global_position)):
				nearest = {"node":node,"name":def.display_name,"id":def.id,"poi":false,"pos":Vector2(node.global_position.x,node.global_position.z)}
		if not nearest.is_empty():
			return nearest
	var area := find(step.marker)
	if area.is_empty():
		area = _far(step.marker)
	var label: String = area.get("name", "")
	var at: Vector3 = (area.node as Node3D).global_position if not area.is_empty() else Vector3.INF
	var place := {}
	match step.type:
		&"interact" when TALK_ROUNDS.has(step.target):
			for who: StringName in TALK_ROUNDS[step.target]:
				if still_to_talk(step, who) and place.is_empty():
					place = find(who)
		&"interact":
			# Con varios iguales (luces, grietas), el más cercano que falte.
			place = _nearest(&"interactable", func(n: Node) -> bool:
				var i := n as Interactable
				return i.enabled and not i.is_done() and step.target in [i.quest_id, i.uid, StringName(String(i.uid).get_slice("/", 1))],
				label)
			if label == "" and not place.is_empty():
				place.name = (place.node as Interactable).prompt
		&"reach":
			place = find(step.target)
		&"collect":
			place = _nearest(&"interactable", func(n: Node) -> bool:
				return n is ResourceNode and StringName((n as ResourceNode).kind) == step.target and not (n as ResourceNode).depleted(),
				LootDrop.resource_name(step.target))
		&"kill", &"boss":
			var def := Database.get_def(&"enemy", step.target) as EnemyDefinition
			if def:
				label = def.display_name
			elif label == "":
				label = "Enemigos"
			var foe := func(n: Node) -> bool:
				var e := n as Enemy
				return e != null and not e.has_meta("coop_suspended") and not e.combatant.has_meta("coop_suspended") and not e.is_dead() and (e.def.id == step.target or e.def.archetype == step.target or e.def.tags.has(step.target) or (step.target == &"elite" and e.elite))
			var fits := func(id: StringName) -> bool:
				var d := Database.get_def(&"enemy", id) as EnemyDefinition
				return id == step.target or (d != null and (d.archetype == step.target or d.tags.has(step.target)))
			var nest := func(n: Node) -> bool: # los grupos lejanos no están cargados: sirve donde aparecen
				var sp := n as EnemySpawner
				return sp.wanted() and (step.target == &"elite" or sp.enemy_ids.any(fits))
			var alive_nest := func(n: Node) -> bool: # y mejor uno donde todavía quede alguno
				var sp := n as EnemySpawner
				if not sp.wanted():
					return false
				if step.target == &"elite":
					return sp.elite_chance >= 1.0 and not sp.is_dead_slot(0)
				return range(sp.count).any(func(i: int) -> bool:
					return not sp.is_dead_slot(i) and fits.call(sp.enemy_ids[i] if i < sp.enemy_ids.size() else sp.enemy_ids[0]))
			if area.is_empty():
				place = _nearest(&"enemies", foe, label)
				for rule: Callable in [alive_nest, nest]:
					if place.is_empty():
						place = _nearest(&"spawners", rule, label)
			else: # los de ese lugar, no uno igual en la otra punta del mapa
				for t: Array in [[&"enemies", foe, AREA], [&"spawners", nest, AREA], [&"enemies", foe, AREA * 2.5], [&"spawners", nest, AREA * 2.5]]:
					if place.is_empty():
						place = _nearest(t[0], func(n: Node) -> bool: return _near(n, at, t[2]) and (t[1] as Callable).call(n), label,
							Vector3.INF if t[2] == AREA else at)
	return place if not place.is_empty() else area

static func _near(n: Node3D, at: Vector3, reach: float) -> bool:
	return Vector2(n.global_position.x - at.x, n.global_position.z - at.z).length() < reach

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

## Cada zona ofrece lo suyo: en las Agujas nadie te manda de vuelta a El Abismo.
static func here(q: QuestDefinition) -> bool:
	return q.region == &"" or q.region == GameSession.world.region

## Misiones que alguien de este nivel ofrece ahora: [{quest, place}].
static func offers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var root := _root()
	if root == null or root.has_method(&"layout_map"):
		return out # en una mazmorra no hay quien ofrezca nada
	for q: QuestDefinition in Database.all(&"quest"):
		if q.auto_start or q.giver == &"" or not here(q) or not QuestService.can_start(q.id):
			continue
		var place := find(q.giver)
		if not place.is_empty():
			out.append({"quest": q.id, "place": place})
	return out

## Lo más cercano al jugador, o a `from`.
static func _nearest(group: StringName, want: Callable, label: String, from := Vector3.INF) -> Dictionary:
	var p := GameSession.player
	var root := _root()
	if not is_instance_valid(p) or root == null:
		return {}
	if from == Vector3.INF:
		from = p.global_position
	var best: Node3D = null
	for n: Node in root.get_tree().get_nodes_in_group(group):
		if not n.get_meta("coop_shadow",false) and not (n.get_parent() and n.get_parent().get_meta("coop_shadow",false)) and want.call(n) and (best == null or (n as Node3D).global_position.distance_squared_to(from) < best.global_position.distance_squared_to(from)):
			best = n
	if best == null:
		return {}
	return {"id": best.name, "name": label, "node": best, "pos": Vector2(best.global_position.x, best.global_position.z), "poi": false}

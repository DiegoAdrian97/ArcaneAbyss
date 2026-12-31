class_name Interactor
extends Node
## Rayo de 3 m con pequeña asistencia; además atrae el botín automático.

const RANGE := 3.0
const SADDLE_RANGE := 4.2 ## desde la silla se mira de más alto
## Coseno del cono de asistencia (~18°).
const ASSIST := 0.95
const PICKUP_RADIUS := 2.5
const LAYER_WORLD := 1
const LAYER_INTERACT := 1 << 5

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var target: Node:
	get:
		return target if is_instance_valid(target) else null
## Se compara por id: un objeto liberado == null y el foco quedaba pegado.
var _target_id := 0
@onready var player: Player = get_parent() as Player

func _physics_process(delta: float) -> void:
	var found := _find() if not player.dead else null
	var id := found.get_instance_id() if found else 0
	if id != _target_id:
		_target_id = id
		target = found
		EventBus.interaction_focus.emit(target)
	_pickup(delta)

func refocus() -> void:
	_target_id = 0

func interact() -> void:
	if not is_instance_valid(target):
		return
	if player.riding.carried() and not Riding.from_saddle(target):
		EventBus.toast.emit("Bajá de la montura primero.", &"info")
		return
	if player.riding.active() and not Riding.from_saddle(target): # baja y lo hace
		if player.riding.flying:
			EventBus.toast.emit("Bajá a tierra primero.", &"mal")
			return
		player.riding.dismount(false, true)
	var gesture := gesture_for(target)
	target.call(&"interact", player)
	if gesture != &"":
		player.viewmodel.gesture_clip(gesture, 0.9 if gesture == &"chest_open" else 0.5)

## Qué hacen las manos según lo que se usa. "" = nada (charlar, leer).
static func gesture_for(thing: Node) -> StringName:
	if thing is Chest:
		return &"chest_open" if not (thing as Chest).is_done() else &""
	if thing is LootDrop:
		return &"pickup"
	var prompt := String(thing.get(&"prompt")) if thing.get(&"prompt") != null else ""
	for word: String in ["Juntar", "Recoger", "Tomar", "Agarrar", "Cortar", "Picar"]:
		if prompt.begins_with(word):
			return &"pickup"
	# Tapas y rejas se levantan con las dos manos.
	for word: String in ["Abrir el baúl", "Abrir las alforjas", "Levantar"]:
		if prompt.begins_with(word):
			return &"chest_open"
	if prompt.begins_with("Empujar"):
		return &"push"
	for word: String in ["Tirar", "Activar"]:
		if prompt.begins_with(word):
			return &"interact"
	for word: String in ["Acariciar", "Darle", "Abrir", "Entrar", "Salir", "Bajar"]:
		if prompt.begins_with(word):
			return &"door"
	return &""

func _usable(n: Object) -> bool:
	return n is Node and (n as Node).has_method(&"interact") and (n as Node).get(&"enabled") != false

func _find() -> Node:
	var space := player.get_world_3d().direct_space_state
	var reach := SADDLE_RANGE if player.riding.active() else RANGE
	var eye := player.eye_position()
	var q := PhysicsRayQueryParameters3D.create(eye, eye + player.aim_dir() * reach, LAYER_WORLD | LAYER_INTERACT, [player.get_rid()])
	q.collide_with_areas = true
	var hit := space.intersect_ray(q)
	# Un usable apagado (marca de misión, cofre ya abierto) no tapa lo que hay detrás.
	while not hit.is_empty() and hit.collider is Area3D and not _usable(hit.collider):
		q.exclude = q.exclude + [hit.rid]
		hit = space.intersect_ray(q)
	if not hit.is_empty() and _usable(hit.collider):
		return hit.collider
	var best: Node = null
	var best_dot := ASSIST
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		var a := n as Node3D
		if a == null or not _usable(a):
			continue
		# Al centro de la caja de uso: el origen son los pies.
		var at := a.global_position + Vector3.UP * ((a as Interactable).use_size.y * 0.5 if a is Interactable else 0.0)
		var to := at - eye
		var d := player.aim_dir().dot(to.normalized())
		if to.length() <= reach and d > best_dot:
			var los := PhysicsRayQueryParameters3D.create(eye, at, LAYER_WORLD, [player.get_rid()])
			var wall := space.intersect_ray(los)
			if wall.is_empty() or (wall.position as Vector3).distance_to(at) < 0.5:
				best = a
				best_dot = d
	if best == null and not hit.is_empty():
		var tree := Vegetation.tree_of(hit)
		if not tree.is_empty():
			return ((hit.collider as Node).get_parent() as Vegetation).target_for(tree)
	return best

## Contrato de botín automático: grupo "pickup_auto" con método collect(player).
func _pickup(delta: float) -> void:
	if player.dead:
		return
	var at := player.global_position + Vector3.UP * 0.8
	for n: Node in get_tree().get_nodes_in_group(&"pickup_auto"):
		var p := n as Node3D
		if p == null or not p.has_method(&"collect"):
			continue
		var d := p.global_position.distance_to(at)
		# El alcance es horizontal: cuesta abajo o en un escalón también se junta.
		var flat := Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length()
		if d < 0.7:
			p.remove_from_group(&"pickup_auto")
			p.call(&"collect", player)
			player.viewmodel.gesture_clip(&"pickup", 0.4)
			AudioService.play(&"recoger", null, 0.06, -4.0)
		elif flat < PICKUP_RADIUS and absf(p.global_position.y - at.y) < PICKUP_RADIUS:
			p.global_position = p.global_position.move_toward(at, delta * (4.0 + (PICKUP_RADIUS - flat) * 6.0))

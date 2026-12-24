class_name Interactor
extends Node
## Rayo de 3 m con pequeña asistencia; además atrae el botín automático.

const RANGE := 3.0
## Coseno del cono de asistencia (~18°).
const ASSIST := 0.95
const PICKUP_RADIUS := 2.5
const LAYER_WORLD := 1
const LAYER_INTERACT := 1 << 5

var target: Node
@onready var player: Player = get_parent() as Player

func _physics_process(delta: float) -> void:
	var found := _find() if not player.dead else null
	if found != target:
		target = found
		EventBus.interaction_focus.emit(target)
	_pickup(delta)

func interact() -> void:
	if is_instance_valid(target):
		target.call(&"interact", player)

func _usable(n: Object) -> bool:
	return n is Node and (n as Node).has_method(&"interact") and (n as Node).get(&"enabled") != false

func _find() -> Node:
	var space := player.get_world_3d().direct_space_state
	var eye := player.eye_position()
	var q := PhysicsRayQueryParameters3D.create(eye, eye + player.aim_dir() * RANGE, LAYER_WORLD | LAYER_INTERACT, [player.get_rid()])
	q.collide_with_areas = true
	var hit := space.intersect_ray(q)
	if not hit.is_empty() and _usable(hit.collider):
		return hit.collider
	var best: Node = null
	var best_dot := ASSIST
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		var a := n as Node3D
		if a == null or not _usable(a):
			continue
		var to := a.global_position - eye
		var d := player.aim_dir().dot(to.normalized())
		if to.length() <= RANGE and d > best_dot:
			var los := PhysicsRayQueryParameters3D.create(eye, a.global_position, LAYER_WORLD, [player.get_rid()])
			var wall := space.intersect_ray(los)
			if wall.is_empty() or (wall.position as Vector3).distance_to(a.global_position) < 0.5:
				best = a
				best_dot = d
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
		if d < 0.7:
			p.remove_from_group(&"pickup_auto")
			p.call(&"collect", player)
			AudioService.play(&"recoger", null, 0.06, -4.0)
		elif d < PICKUP_RADIUS:
			p.global_position = p.global_position.move_toward(at, delta * (4.0 + (PICKUP_RADIUS - d) * 6.0))

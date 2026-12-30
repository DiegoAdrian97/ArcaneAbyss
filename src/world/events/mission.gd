class_name Mission
extends Node3D
## Base de la escena de un encargo: lugares del Valle, enemigos propios, puntos de uso y vida de lo que se cuida.

const MARK := Color("ffd274")

var land: Region
var objective := ""
var target := Vector3.ZERO ## a dónde apunta el rastreador
var bar := -1.0 ## vida (0..1) de lo que se cuida; -1 = sin barra
var enemies: Array[Enemy] = []

class Spot:
	extends Interactable
	var action: Callable
	func _use(_player: Node) -> bool:
		action.call()
		return true

## Dónde empieza, en metros dentro del Valle.
func site() -> Vector2:
	return Vector2.ZERO

func build() -> void:
	pass

func tick(_delta: float, _p: Player) -> void:
	pass

func ground(at: Vector2) -> Vector3:
	var w := Vector3(land.position.x + at.x, 0, land.position.z + at.y)
	w.y = land.height_at(w.x, w.z)
	return w

func floor_at(w: Vector3) -> Vector3:
	return Vector3(w.x, land.height_at(w.x, w.z), w.z)

func put(node: Node3D, at: Vector3, parent: Node3D = null) -> Node3D:
	(parent if parent else self).add_child(node)
	node.global_position = at
	return node

## Algo para usar con la tecla de interactuar.
func spot(at: Vector3, prompt: String, action: Callable, art: Node3D = null) -> Spot:
	var s := Spot.new()
	s.uid = StringName("encargo/%d_%d" % [Jobs.current(), get_child_count()])
	s.prompt = prompt
	s.action = action
	if art:
		s.add_child(art)
	put(s, at)
	return s

func sign_over(node: Node3D, text: String, height: float = 2.3, color: Color = MARK) -> Label3D:
	var l := Props.label(text, color, Vector3(0, height, 0))
	l.visibility_range_end = 70.0
	node.add_child(l)
	return l

func foe(kind: StringName, at: Vector3, elite: bool = false, title: String = "") -> Enemy:
	var e := EnemyFactory.spawn(EnemySpawner.regional_id(GameSession.world.region, kind), EnemyFactory.level_for(GameSession.character.level), EnemyFx.ground_point(get_world_3d(), at),
		{"parent": self, "elite": elite, "state": &"aparicion", "uid": StringName("encargo_%d_%d" % [get_instance_id(), Combatant._next_uid])})
	if e == null:
		return null
	e.raider = true
	if title != "":
		e.display_name = title
	enemies.append(e)
	return e

func alive() -> int:
	var n := 0
	for i in range(enemies.size() - 1, -1, -1):
		if not is_instance_valid(enemies[i]) or enemies[i].is_dead():
			enemies.remove_at(i)
		else:
			n += 1
	return n

## Los que no te están peleando van hacia `at`; devuelve cuántos lo tienen a tiro.
func press(at: Vector3, reach: float = 4.0) -> int:
	var close := 0
	for e in enemies:
		if not is_instance_valid(e) or e.is_dead():
			continue
		e.home = at
		e.leash = 120.0
		if e.global_position.distance_to(at) < reach:
			close += 1
	return close

func say(who: String, text: String, seconds: float = 4.0) -> void:
	EventBus.subtitle.emit(who, text, seconds)

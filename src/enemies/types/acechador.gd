class_name Acechador
extends Enemy
## Bestia veloz: rodea y salta de a dos para obligar a esquivar.

var _pair_wait: float = -1.0

func start_attack(a: Dictionary) -> bool:
	if not super(a):
		return false
	if EnemyAttacks.shape(a) == &"lunge" and _pair_wait < 0.0:
		for n: Node in get_tree().get_nodes_in_group(&"enemies"):
			var mate := n as Acechador
			if mate and mate != self and mate.state == &"persecucion" and mate.global_position.distance_to(global_position) < 12.0:
				mate._pair_wait = 0.35
				break
	_pair_wait = -1.0
	return true

func tick_extra(delta: float) -> void:
	if _pair_wait < 0.0:
		return
	_pair_wait -= delta
	if _pair_wait > 0.0:
		return
	if state == &"persecucion" and target:
		for a: Dictionary in def.attacks:
			if EnemyAttacks.shape(a) == &"lunge" and global_position.distance_to(target.world_position()) <= float(a.get("range", 6.0)) and start_attack(a):
				break
	_pair_wait = -1.0

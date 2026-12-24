class_name EnemyCombatant
extends Combatant
## Combatant enemigo: el dueño puede modificar o anular un golpe (puntos débiles, escudos, fases).

var owner_actor: Node

func receive(hit: HitInfo) -> HitResult:
	hit.target = self
	if dead or not is_instance_valid(owner_actor):
		return HitResult.new()
	if not owner_actor.call(&"filter_hit", hit):
		var r := HitResult.new()
		r.blocked = true
		CombatResolver.emit_event(&"block", hit.source if is_instance_valid(hit.source) else null, self, 0.0, hit.element)
		return r
	return CombatResolver.resolve(hit)

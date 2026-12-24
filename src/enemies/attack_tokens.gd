class_name AttackTokens
extends RefCounted
## Fichas de ataque: limita cuántos enemigos atacan a la vez según la dificultad.

const LIMITS := {
	&"historia": {&"melee": 1, &"distancia": 1},
	&"normal": {&"melee": 2, &"distancia": 1},
	&"dificil": {&"melee": 3, &"distancia": 2},
	&"pesadilla": {&"melee": 4, &"distancia": 2},
}

static var _holders: Dictionary = {&"melee": [], &"distancia": []}

static func limit(pool: StringName) -> int:
	return LIMITS.get(GameSession.difficulty, LIMITS[&"normal"])[pool]

static func holders(pool: StringName) -> Array:
	var list: Array = _holders[pool]
	for i in range(list.size() - 1, -1, -1):
		if not is_instance_valid(list[i]):
			list.remove_at(i)
	return list

static func acquire(who: Object, pool: StringName) -> bool:
	var list := holders(pool)
	if list.has(who):
		return true
	if list.size() >= limit(pool):
		return false
	list.append(who)
	return true

static func release(who: Object) -> void:
	for pool: StringName in _holders:
		(_holders[pool] as Array).erase(who)

static func reset() -> void:
	for pool: StringName in _holders:
		(_holders[pool] as Array).clear()

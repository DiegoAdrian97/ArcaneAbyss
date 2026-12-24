class_name ExpeditionModifiers
extends RefCounted
## Suma de los modificadores elegidos (data/modifier) en una sola tabla de reglas.

var enemy_stats: Dictionary[StringName, float] = {}
var count_mult: float = 1.0
var extra_elites: int = 0
var gravity_mult: float = 1.0
var time_limit: float = 0.0
var flags: Array[StringName] = []

func _init(ids: Array = []) -> void:
	for m in Expedition.modifier_defs(ids):
		for k: StringName in m.enemy_stats:
			enemy_stats[k] = enemy_stats.get(k, 0.0) + m.enemy_stats[k]
		count_mult *= m.enemy_count_mult
		extra_elites += m.extra_elites
		gravity_mult *= m.gravity_mult
		if m.time_limit > 0.0:
			time_limit = m.time_limit
		flags.append_array(m.flags)

func apply_to(e: Enemy) -> void:
	for k: StringName in enemy_stats:
		e.combatant.stats.add_mod(&"expedicion", k, enemy_stats[k], StatBlock.FLAT)

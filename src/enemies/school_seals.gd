class_name SchoolSeals
extends RefCounted
## Sellos de jefe: bloquean una escuela por unos segundos, nunca todas.
## SpellCaster.can_cast debe consultar is_sealed(); el jefe además anula el daño sellado.

const MAX_SEALED := 2
const META := &"escuelas_selladas"

static func is_sealed(c: Combatant, element: StringName) -> bool:
	if not is_instance_valid(c) or not c.has_meta(META):
		return false
	return c.clock < float((c.get_meta(META) as Dictionary).get(element, 0.0))

static func active(c: Combatant) -> Array:
	var seals: Dictionary = c.get_meta(META, {})
	return seals.keys().filter(func(e: StringName) -> bool: return is_sealed(c, e))

static func seal(c: Combatant, element: StringName, seconds: float) -> bool:
	if active(c).size() >= MAX_SEALED:
		return false
	var seals: Dictionary = c.get_meta(META, {})
	seals[element] = c.clock + seconds
	c.set_meta(META, seals)
	return true

static func clear(c: Combatant) -> void:
	c.remove_meta(META)

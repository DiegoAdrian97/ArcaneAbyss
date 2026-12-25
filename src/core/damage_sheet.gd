class_name DamageSheet
extends RefCounted
## Cuánto pega el personaje con lo que lleva puesto, en números que se pueden comparar: promedio con críticos,
## contra alguien sin armadura ni resistencias.

## Parte del daño de arma que suma un bastón o una varita a su disparo.
const FOCUS := 0.5
const WAND := 0.55

## Disparo básico de bastón (o varita, más débil y más rápida): el hechizo más el arma.
static func basic_spell(s: StatBlock, spell_damage: float, kind: StringName) -> float:
	return (spell_damage + s.get_stat(&"dano_arma") * FOCUS) * (WAND if kind == &"varita" else 1.0)

## {golpe, segundo, hechizo, extra: {stat: valor por golpe}}
static func of(s: StatBlock, weapon: ItemDefinition) -> Dictionary:
	var kind: StringName = weapon.category if weapon else &""
	var crit := 1.0 + clampf(s.get_stat(&"critico_prob") / 100.0, 0.0, 1.0) * (s.get_stat(&"critico_dano") / 100.0 - 1.0)
	var all := 1.0 + s.get_stat(&"dano_total_pct") / 100.0
	var extra := {}
	var added := 0.0
	for stat: StringName in CombatResolver.ON_HIT:
		var element: StringName = CombatResolver.ON_HIT[stat][0]
		var bonus: StringName = CombatResolver.DOT_BONUS.get(CombatResolver.ON_HIT[stat][1], StringName("dano_%s_pct" % element))
		var n := s.get_stat(stat) * (1.0 + s.get_stat(bonus) / 100.0)
		if n > 0.0:
			extra[stat] = n
			added += n
	var spell := Formulas.BASE_POWER * (1.0 + s.get_stat(&"poder_magico") / 100.0) * (1.0 + s.get_stat(&"dano_hechizo_pct") / 100.0)
	var element_pct := s.get_stat(StringName("dano_%s_pct" % weapon.element)) if weapon and weapon.element != &"" else 0.0
	var hit := s.get_stat(&"dano_arma") * (1.0 + s.get_stat(&"dano_arma_pct") / 100.0)
	if kind in [&"baston", &"varita"]:
		hit = basic_spell(s, spell, kind)
	hit = hit * (1.0 + element_pct / 100.0) * all * crit + added
	return {"golpe": hit, "segundo": hit * (weapon.weapon_speed if weapon else 1.0) * s.get_stat(&"vel_ataque") / 100.0,
		"hechizo": spell * all * crit + added * CombatResolver.ON_HIT_SPELL, "extra": extra}

static func _build(c: CharacterState, equipment: Dictionary) -> Dictionary:
	var copy := CharacterState.new()
	copy.level = c.level
	copy.attr = c.attr
	copy.talents = c.talents
	for slot: StringName in equipment:
		copy.equipment[slot] = equipment[slot]
	var weapon: ItemInstance = copy.equipment.get(&"arma_principal")
	return of(CharacterStats.build(copy), weapon.definition() if weapon and not weapon.broken() else null)

static func now(c: CharacterState) -> Dictionary:
	return _build(c, c.equipment)

## El daño que tendría poniéndose `it` en `slot` (cuenta los conjuntos que arma o rompe).
static func wearing(c: CharacterState, it: ItemInstance, slot: StringName) -> Dictionary:
	var eq := c.equipment.duplicate()
	eq[slot] = it
	if slot == &"arma_principal" and it.definition().two_handed:
		eq.erase(&"arma_secundaria")
	elif slot == &"arma_secundaria" and eq.has(&"arma_principal") and (eq[&"arma_principal"] as ItemInstance).definition().two_handed:
		eq.erase(&"arma_principal")
	return _build(c, eq)

## Cuánto baja el golpe y el hechizo si se saca cada cosa: [{slot, item, golpe, hechizo}], de la que más suma a la que menos.
static func by_piece(c: CharacterState) -> Array[Dictionary]:
	var full := now(c)
	var out: Array[Dictionary] = []
	for slot: StringName in c.equipment:
		var eq := c.equipment.duplicate()
		eq.erase(slot)
		var bare := _build(c, eq)
		out.append({"slot": slot, "item": c.equipment[slot], "golpe": full.golpe - bare.golpe, "hechizo": full.hechizo - bare.hechizo})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return maxf(a.golpe, a.hechizo) > maxf(b.golpe, b.hechizo))
	return out

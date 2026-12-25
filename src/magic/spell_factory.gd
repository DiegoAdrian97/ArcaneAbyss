class_name SpellFactory
extends RefCounted
## Compone y valida hechizos elemento.forma.modificador desde los datos de runas.

const ELEMENTS: Array[StringName] = [&"fuego", &"hielo", &"electricidad", &"oscuridad", &"arcano", &"gravedad"]
const FORMS: Array[StringName] = [&"proyectil", &"rayo", &"area", &"escudo"]
const MODIFIERS: Array[StringName] = [&"ninguno", &"explosion", &"encadenamiento", &"persistencia", &"absorcion"]
const TIER_LEVELS: Array[int] = [1, 10, 20, 35, 50, 75, 100]

static func make_key(element: StringName, form: StringName, modifier: StringName = &"ninguno") -> StringName:
	return StringName("%s.%s.%s" % [element, form, modifier])

static func all_keys() -> Array[StringName]:
	var out: Array[StringName] = []
	for e in ELEMENTS:
		for f in FORMS:
			for m in MODIFIERS:
				out.append(make_key(e, f, m))
	return out

static func tier_for(level: int) -> int:
	var t := 0
	for i in TIER_LEVELS.size():
		if level >= TIER_LEVELS[i]:
			t = i
	return t

## "" = se puede forjar. character null = solo validez de las piezas.
static func validate(element: StringName, form: StringName, modifier: StringName, character: CharacterState = null) -> StringName:
	if not ELEMENTS.has(element) or not FORMS.has(form) or not MODIFIERS.has(modifier):
		return &"combinacion_invalida"
	var needed: Array[StringName] = [element, form]
	if modifier != &"ninguno":
		needed.append(modifier)
	for id in needed:
		if Database.get_def(&"rune", id) == null:
			return &"runa_desconocida"
		if character and not character.runes.has(id):
			return StringName("falta_runa_" + id)
	return &""

static func build(element: StringName, form: StringName, modifier: StringName = &"ninguno", caster: Combatant = null) -> SpellSpec:
	var s := SpellSpec.new()
	s.element = element
	s.form = form
	s.modifier = modifier
	s.key = make_key(element, form, modifier)
	s.invalid_reason = validate(element, form, modifier)
	if s.invalid_reason != &"":
		return s
	s.valid = true
	var e := Database.get_def(&"rune", element) as RuneDefinition
	var f := Database.get_def(&"rune", form) as RuneDefinition
	var m: RuneDefinition = Database.get_def(&"rune", modifier) as RuneDefinition if modifier != &"ninguno" else RuneDefinition.new()
	var o: SpellDefinition = Database.get_def(&"spell", s.key) as SpellDefinition
	if o == null:
		o = SpellDefinition.new()
	var st: StatBlock = caster.stats if caster and caster.stats else StatBlock.new()

	s.name = o.display_name if o.display_name else _default_name(e, f, m)
	s.description = o.description if o.description else ("%s %s %s" % [f.description, e.description, m.description]).strip_edges()
	s.color = e.color
	s.tier = tier_for(caster.level if caster else 1)

	var bonus := 1.0 + (st.get_stat(StringName("dano_%s_pct" % element)) + st.get_stat(StringName("dano_%s_pct" % form))
		+ st.get_stat(StringName("dano_%s_pct" % modifier))) / 100.0
	if form == &"area" and st.has_flag(&"muro"):
		bonus *= 1.3
	var power := st.get_stat(&"poder_magico")
	var base_damage: float = o.damage if o.damage >= 0.0 else Formulas.BASE_POWER * e.damage_mult * f.damage_mult * m.damage_mult
	var growth := (1.0 + power / 100.0) * bonus
	# Lo que suma la ropa no encarece el hechizo.
	s.damage = base_damage * growth * (1.0 + st.get_stat(&"dano_hechizo_pct") / 100.0)

	var base_cost: float = o.cost if o.cost >= 0.0 else Formulas.BASE_COST * e.cost_mult * f.cost_mult * m.cost_mult
	# Pegar más fuerte cuesta más: el doble de daño, casi un cuarto más de maná.
	s.cost = base_cost * pow(maxf(1.0, growth), 0.3) * (1.0 - clampf(st.get_stat(&"reduccion_costo") / 100.0, 0.0, 0.75))
	var base_cd: float = o.cooldown if o.cooldown >= 0.0 else f.cooldown * m.cooldown_mult * e.cooldown_mult
	s.cooldown = base_cd * (1.0 - clampf(st.get_stat(&"reduccion_enfriamiento") / 100.0, 0.0, 0.6))

	var dur_mult := 1.0 + st.get_stat(&"duracion_pct") / 100.0
	s.duration = (o.duration if o.duration >= 0.0 else (f.duration + m.duration) * m.duration_mult) * dur_mult
	s.range = o.cast_range if o.cast_range >= 0.0 else f.cast_range
	s.radius = (o.radius if o.radius >= 0.0 else maxf(f.radius, m.radius))
	if form == &"area" or m.radius > 0.0:
		s.radius *= 1.0 + st.get_stat(&"radio_area_pct") / 100.0
	s.speed = (o.speed if o.speed >= 0.0 else f.speed) * (1.0 + st.get_stat(&"vel_proyectil_pct") / 100.0)
	s.tick = o.tick if o.tick >= 0.0 else (m.tick if m.tick > 0.0 else f.tick)
	s.max_targets = o.max_targets if o.max_targets >= 0 else f.max_targets
	s.jumps = o.jumps if o.jumps >= 0 else m.jumps
	if s.jumps > 0:
		s.jumps += int(st.get_stat(&"saltos_extra"))
	s.jump_falloff = o.jump_falloff if o.jump_falloff >= 0.0 else m.jump_falloff
	s.absorb = m.absorb
	if f.shield_mult > 0.0:
		s.shield = Formulas.BASE_POWER * f.shield_mult * (1.0 + power / 100.0) * bonus
	if form == &"proyectil":
		s.count = 1 + int(st.get_stat(&"proyectiles_extra"))
	for status: Dictionary in e.statuses:
		var potency := float(status.get("potency", 0.0))
		if status.get("scales", false):
			potency *= s.damage
		s.statuses.append({"id": StringName(status.id), "seconds": float(status.get("seconds", 0.0)) * dur_mult, "potency": potency})
	return s

static func _default_name(e: RuneDefinition, f: RuneDefinition, m: RuneDefinition) -> String:
	var suffix := {&"explosion": " explosivo", &"encadenamiento": " encadenado", &"persistencia": " persistente", &"absorcion": " absorbente"}
	var text: String = "%s de %s%s" % [f.display_name, e.display_name.to_lower(), suffix.get(m.id, "")]
	return text

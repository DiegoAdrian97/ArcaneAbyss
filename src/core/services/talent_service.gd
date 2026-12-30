class_name TalentService
extends RefCounted
## Talentos: escalones, exclusiones y reasignación en la aldea. Errores como StringName ("" = ok).

## Puntos gastados en el árbol necesarios para cada escalón (índice = tier).
const TIER_POINTS: Array[int] = [0, 5, 10, 18, 25]
const VILLAGE_REGIONS: Array[StringName] = [&"valle", &"ciudad", &"agujas"]

## Cada clase ve solo lo suyo: el árbol del oficio y uno por especialización (Arcano: uno por saber).
const CLASS_TREES := {
	"Guerrero": [&"arsenal", &"berserker", &"centinela"], "Asesino": [&"filo", &"destripador", &"alquimia"],
	"Ninja": [&"senda", &"sombra", &"ilusion"], "Arcano": [&"arcana", &"piromancia", &"criomancia", &"electromancia"],
	"Mentalista": [&"mente", &"dominio", &"gravitomancia"], "Druida": [&"raiz", &"savia", &"corteza"],
}
## Sin clase (partidas anteriores a las clases, banco de pruebas): las siete escuelas de siempre.
const SCHOOLS: Array[StringName] = [&"piromancia", &"criomancia", &"electromancia", &"nigromancia", &"arcana", &"gravitomancia", &"arsenal"]

## Elementos que las técnicas de la clase usan de verdad. Sin clase, los seis.
static func elements_of(role: String) -> Array:
	if not SpellFactory.Kit.SKILLS.has(role):
		return SpellFactory.ELEMENTS
	var used := {}
	for skill: Array in SpellFactory.Kit.SKILLS[role]:
		used[StringName(skill[2])] = true
	return SpellFactory.ELEMENTS.filter(func(e: StringName) -> bool: return used.has(e))

static func trees_for(role: String) -> Array:
	return CLASS_TREES.get(role, SCHOOLS)

## Devuelve los puntos puestos en árboles que ya no son de la clase. Retorna cuántos.
static func refund_foreign() -> int:
	var c := GameSession.character
	if c == null or not CLASS_TREES.has(c.hero_class):
		return 0
	var back := 0
	for id: StringName in c.talents.keys():
		var t := Database.get_def(&"talent", id) as TalentDefinition
		if t == null or t.school not in CLASS_TREES[c.hero_class]:
			back += rank(id)
			c.talents.erase(id)
	if back > 0:
		c.talent_points += back
		EventBus.talents_changed.emit()
		EventBus.toast.emit("Los talentos ahora son de tu clase. Recuperaste %d %s." % [back, "punto" if back == 1 else "puntos"], &"bien")
	return back

static func rank(id: StringName) -> int:
	return int(GameSession.character.talents.get(id, 0))

static func points_in(school: StringName) -> int:
	var n := 0
	for id: StringName in GameSession.character.talents:
		var t := Database.get_def(&"talent", id) as TalentDefinition
		if t and t.school == school:
			n += rank(id)
	return n

static func points_needed(tier: int) -> int:
	return TIER_POINTS[clampi(tier, 0, TIER_POINTS.size() - 1)]

static func can_learn(id: StringName) -> StringName:
	var t := Database.get_def(&"talent", id) as TalentDefinition
	if t == null:
		return &"no_existe"
	if t.school not in trees_for(GameSession.character.hero_class):
		return &"otra_clase"
	if rank(id) >= t.max_rank:
		return &"maximo"
	if GameSession.character.talent_points <= 0:
		return &"sin_puntos"
	if points_in(t.school) < points_needed(t.tier):
		return &"escalon"
	for r in t.requires:
		if rank(r) <= 0:
			return &"requisito"
	if t.exclusive_group != &"":
		for other: StringName in GameSession.character.talents:
			var o := Database.get_def(&"talent", other) as TalentDefinition
			if other != id and o and o.exclusive_group == t.exclusive_group and rank(other) > 0:
				return &"exclusivo"
	return &""

static func learn(id: StringName) -> StringName:
	var err := can_learn(id)
	if err != &"":
		return err
	GameSession.character.talents[id] = rank(id) + 1
	GameSession.character.talent_points -= 1
	EventBus.talents_changed.emit()
	return &""

## Cambia todos los puestos por `wanted`, hasta donde alcancen los puntos y las reglas del árbol.
static func set_all(wanted: Dictionary) -> void:
	var c := GameSession.character
	if c.talents == wanted:
		return
	for id: StringName in c.talents:
		c.talent_points += rank(id)
	c.talents.clear()
	var left: Array = []
	for id: Variant in wanted:
		for i in int(wanted[id]):
			left.append(StringName(id))
	# De a vueltas: un escalón se abre recién con los puntos del anterior.
	var moved := true
	while moved:
		moved = false
		for id: StringName in left.duplicate():
			if can_learn(id) == &"":
				c.talents[id] = rank(id) + 1
				c.talent_points -= 1
				left.erase(id)
				moved = true
	EventBus.talents_changed.emit()

static func can_respec() -> bool:
	return not GameSession.in_combat and not GameSession.world.expedition.get(&"active", false) \
		and VILLAGE_REGIONS.has(GameSession.world.region)

static func respec() -> bool:
	if not can_respec():
		return false
	for id: StringName in GameSession.character.talents:
		GameSession.character.talent_points += rank(id)
	GameSession.character.talents.clear()
	EventBus.talents_changed.emit()
	return true

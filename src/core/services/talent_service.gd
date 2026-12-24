class_name TalentService
extends RefCounted
## Talentos: escalones, exclusiones y reasignación en la aldea. Errores como StringName ("" = ok).

## Puntos gastados en el árbol necesarios para cada escalón (índice = tier).
const TIER_POINTS: Array[int] = [0, 5, 10, 18, 25]
const VILLAGE_REGIONS: Array[StringName] = [&"valle", &"ciudad", &"agujas"]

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

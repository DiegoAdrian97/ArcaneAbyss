class_name CharacterStats
extends RefCounted
## Arma el StatBlock del jugador desde su estado. Se reconstruye entero cada vez.

const BASE := {
	&"resistencia_max": Formulas.BASE_STAMINA, &"mana_regen": Formulas.MANA_REGEN_PCT,
	&"resistencia_regen": Formulas.STAMINA_REGEN, &"critico_prob": 5.0, &"critico_dano": 150.0,
	&"vel_mov": 100.0, &"vel_ataque": 100.0, &"vel_lanzamiento": 100.0, &"bloqueo_pct": 40.0, &"dano_arma": 6.0,
}

const LEGACIES := [
	["Sin legado",0,&"",0.0],
	["Caminante · +5 % de movimiento",1,&"vel_mov",5.0],
	["Buscador · +8 de hallazgo mágico",2,&"hallazgo_magico",8.0],
	["Vigía · +15 de resistencia máxima",3,&"resistencia_max",15.0],
	["Custodio · +8 % de resistencia al control",5,&"res_control",8.0]
]

static func legacy_unlocked(c: CharacterState,index: int) -> bool:
	return c.level >= Formulas.MAX_LEVEL and index>=0 and index<LEGACIES.size() and int(c.stats_log.get(&"renombre",0))>=int(LEGACIES[index][1])*10000

static func build(c: CharacterState, out: StatBlock = null) -> StatBlock:
	var s := out if out else StatBlock.new()
	s.clear()
	var legacy := int(c.stats_log.get(&"legado",0))
	if legacy>0 and legacy_unlocked(c,legacy):
		s.add_mod(&"legado",LEGACIES[legacy][2],LEGACIES[legacy][3])
	if c.hero_class == "Arcano":
		s.add_flag(&"disciplina", &"regen_arcana")
	var discipline := SpellFactory.Kit.passives(c.hero_class, c.level)
	for stat: StringName in discipline:
		s.add_mod(&"disciplina", stat, discipline[stat])
	for k: StringName in BASE:
		s.set_base(k, BASE[k])
	s.set_base(&"vida_max", Formulas.BASE_LIFE + Formulas.LIFE_PER_LEVEL * (c.level - 1))
	s.set_base(&"mana_max", Formulas.BASE_MANA + Formulas.MANA_PER_LEVEL * (c.level - 1))
	for a: StringName in Formulas.ATTRIBUTES:
		var pts: int = c.attr.get(a, 0)
		if pts == 0:
			continue
		for st: StringName in Formulas.ATTR_FLAT.get(a, {}):
			s.add_mod(a, st, Formulas.ATTR_FLAT[a][st] * pts)
		for st: StringName in Formulas.ATTR_PCT.get(a, {}):
			s.add_mod(a, st, Formulas.ATTR_PCT[a][st] * pts, StatBlock.PCT)
	_equipment(c, s)
	for id: StringName in c.talents:
		var t := Database.get_def(&"talent", id) as TalentDefinition
		var rank: int = c.talents[id]
		if t == null or rank <= 0:
			continue
		var src := StringName("talento:" + id)
		for st: StringName in t.stats_per_rank:
			s.add_mod(src, st, t.stats_per_rank[st] * rank)
		for st: StringName in t.pct_per_rank:
			s.add_mod(src, st, t.pct_per_rank[st] * rank, StatBlock.PCT)
		for f: StringName in t.flags:
			s.add_flag(src, f)
	for def: Resource in Database.all(&"milestone"):
		var m := def as MilestoneDefinition
		if c.level >= m.level:
			var src := StringName("hito:" + m.id)
			for st: StringName in m.stats:
				s.add_mod(src, st, m.stats[st])
			for f: StringName in m.flags:
				s.add_flag(src, f)
	return s

## Lo que cuenta para los conjuntos: cada objeto entero, por su base y por su legendario.
static func worn_ids(c: CharacterState) -> Dictionary:
	var worn := {}
	for it: ItemInstance in c.equipment.values():
		if not it.broken():
			worn[it.base_id] = true
			if it.legendary_id != &"":
				worn[it.legendary_id] = true
	return worn

static func _equipment(c: CharacterState, s: StatBlock) -> void:
	for slot: StringName in c.equipment:
		var it: ItemInstance = c.equipment[slot]
		if it.broken():
			continue
		var src := StringName("equipo:" + slot)
		var totals := it.stat_totals()
		for st: StringName in totals:
			# El arma equipada reemplaza el golpe desarmado.
			if st == &"dano_arma" and slot == &"arma_principal":
				s.set_base(&"dano_arma", 0.0)
			# El bloqueo del escudo reemplaza al del arma.
			if st == &"bloqueo_pct" and slot == &"arma_secundaria":
				s.set_base(&"bloqueo_pct", 0.0)
			s.add_mod(src, st, float(totals[st]) * (0.35 if slot == &"arma_secundaria" and st == &"dano_arma" else 1.0))
		var leg := it.legendary()
		if leg:
			for f: StringName in leg.flags:
				s.add_flag(src, f)
	var worn := worn_ids(c)
	for def: Resource in Database.all(&"collection"):
		var col := def as CollectionDefinition
		var n := col.pieces.filter(func(p: StringName) -> bool: return worn.has(p)).size()
		var src := StringName("coleccion:" + col.id)
		if col.power(n) > 0.0:
			s.add_mod(StringName("tramo:" + col.id), &"dano_total_pct", col.power(n))
		if col.gear and n >= 4 and CollectionDefinition.SPECIALTY.has(col.kind):
			var bonus: Array = CollectionDefinition.SPECIALTY[col.kind]
			s.add_mod(StringName("tramo:" + col.id), bonus[0], bonus[1])
		if col.gear and n == 7:
			s.add_mod(src, &"hallazgo_magico", CollectionDefinition.COMPLETE_FIND)
		for need: int in col.bonuses:
			if n >= need:
				for st: StringName in col.bonuses[need]:
					s.add_mod(src, st, float(col.bonuses[need][st]))
		for need: int in col.flag_bonuses:
			if n >= need:
				s.add_flag(src, StringName(col.flag_bonuses[need]))

extends "res://tests/test_case.gd"
## Simulación analítica de niveles 1–100 para 5 builds, contra el enemigo normal mediano de data/enemy.
## Supuestos (cambiar acá si el juego real difiere): conjurar ocupa 0,5 s; arma activa el 80 % del tiempo libre;
## 30 s entre peleas (caminar, botín, misiones); el tutorial suma 3 min al nivel 1; sin legendarios.
## ánimas = 20 % extra del daño de hechizos del invocador (+ poder de invocación).
## "Sin atributo obligatorio": repartiendo sus puntos, TTK ≤ 9,5 s (1,6× el tope) y 4+ golpes.
## Ranuras de hechizo: 1 (nv1-2), 2 (nv3-4), 3 desde nv5.

const CAST_TIME := 0.5
const WEAPON_UPTIME := 0.8
const WINDOW := 20.0
const TRAVEL := 30.0
const TTK := Vector2(1.2, 6.0)
const HITS := Vector2(4.0, 12.5)
const MAX_RATIO := 2.2

## spells: [clave, cada cuántos segundos]. prefs: afijos preferidos en orden.
const BUILDS := {
	"caballero_arcano": {"arma": "espada", "mano": "escudo", "familia": "placas", "trees": ["arsenal", "arcana"],
		"attr": {"vitalidad": 0.2, "fortaleza": 0.2, "destreza": 0.45, "intelecto": 0.15},
		"spells": [["arcano.proyectil.ninguno", 2.55], ["arcano.escudo.absorcion", 14.0], ["arcano.rayo.ninguno", 12.0]],
		"prefs": ["destreza_arma", "verdugo_arma", "filo", "vigor", "guardia", "saña", "mana"]},
	"tormenta_glacial": {"arma": "baston", "mano": "", "familia": "tunica", "trees": ["criomancia", "electromancia"],
		"attr": {"intelecto": 0.5, "voluntad": 0.2, "vitalidad": 0.3},
		"spells": [["hielo.proyectil.ninguno", 2.5], ["hielo.area.encadenamiento", 10.0], ["electricidad.rayo.encadenamiento", 6.0]],
		"prefs": ["poder", "archimago", "escarcha", "centella", "mana", "vigor"]},
	"invocador_oscuro": {"arma": "varita", "mano": "grimorio", "familia": "tunica", "trees": ["nigromancia", "arcana"],
		"attr": {"intelecto": 0.45, "voluntad": 0.25, "vitalidad": 0.3},
		"animas": 0.2, "spells": [["oscuridad.proyectil.ninguno", 2.2], ["oscuridad.area.persistencia", 12.0]],
		"prefs": ["poder", "archimago", "penumbra", "animero", "mana", "vigor"]},
	"mago_gravedad": {"arma": "baston", "mano": "", "familia": "tunica", "trees": ["gravitomancia", "arcana"],
		"attr": {"intelecto": 0.5, "voluntad": 0.2, "vitalidad": 0.2, "fortaleza": 0.1},
		"spells": [["gravedad.proyectil.ninguno", 2.5], ["gravedad.area.explosion", 10.0], ["gravedad.rayo.ninguno", 6.0]],
		"prefs": ["poder", "archimago", "peso", "mana", "vigor", "guardia"]},
	"arquero": {"arma": "arco", "mano": "", "familia": "cuero", "trees": ["arsenal", "piromancia"],
		"attr": {"destreza": 0.65, "vitalidad": 0.25, "fortaleza": 0.1},
		"spells": [["fuego.proyectil.ninguno", 4.0]],
		"prefs": ["destreza_arma", "verdugo_arma", "filo", "saña", "celeridad", "vigor"]},
}
const LEVELS: Array[int] = [1, 2, 3, 5, 8, 10, 12, 15, 20, 25, 30, 35, 40, 45, 50, 60, 65, 70, 80, 90, 100]

## Enemigo normal de referencia: promedio ponderado (sin esbirros ni jefes) de las regiones del nivel;
## por encima de 35, los estratos del Abismo.
func _enemy(level: int) -> Dictionary:
	var pools: Array = []
	if level < 35:
		for r: RegionDefinition in Database.all(&"region"):
			if level >= r.level_min and level <= r.level_max:
				pools.append_array(r.enemies)
	if pools.is_empty():
		for s: StratumDefinition in Database.all(&"stratum"):
			pools.append_array(s.enemies)
	var out := {"hp": 0.0, "dmg": 0.0, "xp": 0.0, "armor": 0.0}
	var total := 0.0
	for entry: Dictionary in pools:
		var e := Database.get_def(&"enemy", StringName(entry.id)) as EnemyDefinition
		if e.archetype == &"esbirro":
			continue
		var w: float = entry.weight
		total += w
		out.hp += e.base_hp * w
		out.dmg += e.base_damage * w
		out.xp += e.base_xp * w
		out.armor += e.armor * w
	for k: String in out:
		out[k] /= total
	return out

func _best(level: int, filter: Callable) -> ItemDefinition:
	var best: ItemDefinition = null
	for d: ItemDefinition in Database.all(&"item"):
		if d.droppable and d.level_req <= level and filter.call(d) and (best == null or d.level_req > best.level_req):
			best = d
	return best

func _wear(c: CharacterState, slot: StringName, d: ItemDefinition, level: int, prefs: Array) -> void:
	if d == null:
		return
	var it := ItemInstance.new()
	it.base_id = d.id
	it.level = level
	it.durability = d.max_durability
	var n := 0 if level < 5 else (1 if level < 15 else (2 if level < 40 else 3))
	var used: Array = []
	for id: String in prefs:
		var a := Database.get_def(&"affix", StringName(id)) as AffixDefinition
		if it.affixes.size() >= n:
			break
		if a.min_level <= level and (a.slots.is_empty() or a.slots.has(d.slot)) and not used.has(a.stat):
			used.append(a.stat)
			it.affixes.append({"id": a.id, "value": (a.min_value + a.max_value) * 0.5 * (1.0 + a.per_level * (level - 1))})
	c.equipment[slot] = it

func _character(b: Dictionary, level: int, attr: Dictionary) -> CharacterState:
	GameSession.new_game(0, "Balance", &"normal")
	var c := GameSession.character
	c.level = level
	for a: String in attr:
		c.attr[StringName(a)] = floori(Formulas.ATTR_PER_LEVEL * (level - 1) * float(attr[a]))
	var cat := func(name: String) -> Callable:
		return func(d: ItemDefinition) -> bool: return d.category == StringName(name)
	_wear(c, &"arma_principal", _best(level, cat.call(b.arma)), level, b.prefs)
	if b.mano != "":
		_wear(c, &"arma_secundaria", _best(level, cat.call(b.mano)), level, b.prefs)
	for slot: StringName in [&"cabeza", &"torso", &"manos", &"piernas", &"botas"]:
		_wear(c, slot, _best(level, func(d: ItemDefinition) -> bool: return d.slot == slot and d.tags.has(StringName(b.familia))), level, b.prefs)
	for slot: StringName in [&"amuleto", &"anillo_1", &"anillo_2"]:
		var kind := &"amuleto" if slot == &"amuleto" else &"anillo"
		_wear(c, slot, _best(level, func(d: ItemDefinition) -> bool: return d.slot == kind), level, b.prefs)
	# Talentos con las reglas reales: alterna árboles respetando escalones y exclusiones.
	c.talent_points = level - 1
	var progress := true
	while progress and c.talent_points > 0:
		progress = false
		for tree_name: String in b.trees:
			var list: Array = Database.all(&"talent").filter(func(t: TalentDefinition) -> bool: return t.school == StringName(tree_name))
			list.sort_custom(func(x: TalentDefinition, y: TalentDefinition) -> bool:
				return x.tier > y.tier if x.tier != y.tier else String(x.id) < String(y.id))
			for t: TalentDefinition in list:
				if TalentService.learn(t.id) == &"":
					progress = true
					break
	GameSession.rebuild_stats()
	return c

func _simulate(b: Dictionary, level: int, attr: Dictionary) -> Dictionary:
	var c := _character(b, level, attr)
	var st := GameSession.stats
	var e := _enemy(level)
	var me := actor(Combatant.Faction.PLAYER, 100.0, Vector3.ZERO, level)
	me.stats = st
	var crit := 1.0 + clampf(st.get_stat(&"critico_prob") / 100.0, 0.0, 1.0) * (st.get_stat(&"critico_dano") / 100.0 - 1.0)
	var mit := Formulas.armor_mitigation(e.armor, level)
	var cast_time := CAST_TIME * 100.0 / st.get_stat(&"vel_lanzamiento")
	var dps := 0.0
	var rate := 0.0
	var spend := 0.0
	var slots := 1 if level < 3 else (2 if level < 5 else 3)
	for s: Array in (b.spells as Array).slice(0, slots):
		var p := String(s[0]).split(".")
		var spec := SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2]), me)
		var every := maxf(s[1], spec.cooldown)
		rate += 1.0 / every
		spend += spec.cost * ceilf(WINDOW / every)
		if spec.form == &"escudo":
			continue
		var hits := float(spec.count)
		if spec.form == &"area" and spec.modifier == &"explosion":
			hits = SpellArea.NOVA_MULT
		elif spec.form == &"area" and spec.duration > 0.0 and spec.tick > 0.0:
			hits = minf(spec.duration / spec.tick, 4.0)
		var bonus := 1.0
		if spec.element == &"electricidad":
			bonus = 1.15
		elif spec.element == &"fuego":
			bonus += st.get_stat(&"dano_quemados_pct") / 200.0
		elif spec.element == &"hielo":
			bonus += st.get_stat(&"dano_congelados_pct") / 300.0
		elif spec.element == &"oscuridad":
			bonus += st.get_stat(&"dano_malditos_pct") / 200.0
		dps += spec.damage * hits * crit * bonus * mit / every
		if spec.element == &"fuego":
			dps += spec.statuses[0].potency * minf(1.0, spec.statuses[0].seconds / every)
	# Ánimas: no hay simulación de IA, se estima como fracción del daño de hechizos.
	dps *= 1.0 + float(b.get("animas", 0.0)) * (1.0 + st.get_stat(&"poder_invocacion_pct") / 100.0)
	var weapon := c.equipment[&"arma_principal"].definition() as ItemDefinition
	var swing: float = weapon.weapon_speed * st.get_stat(&"vel_ataque") / 100.0
	var free := clampf(1.0 - rate * cast_time, 0.0, 1.0)
	dps += st.get_stat(&"dano_arma") * (1.0 + st.get_stat(&"dano_arma_pct") / 100.0) * swing * crit * mit * free * WEAPON_UPTIME
	var regen_share := clampf(1.0 - Formulas.REGEN_DELAY * rate, 0.0, 1.0)
	var mana := st.get_stat(&"mana_max") * (1.0 + st.get_stat(&"mana_regen") / 100.0 * regen_share * WINDOW)
	# La misma rotación ya incluye ataques de arma en el DPS. Solo contar
	# la mitad como aciertos con devolución aprovechable (sin sobrellenado).
	var basics := floorf(swing * free * WEAPON_UPTIME * WINDOW * 0.5)
	mana += basics * Formulas.basic_mana_back(st.get_stat(&"mana_max"), StringName(b.arma))
	var taken := Formulas.enemy_damage(e.dmg, level) * Formulas.armor_mitigation(st.get_stat(&"armadura"), level)
	return {"dps": dps, "ttk": Formulas.enemy_hp(e.hp, level) / dps, "hits": st.get_stat(&"vida_max") / taken,
		"mana": mana, "spend": spend}

func test_story_progression() -> void:
	for level in LEVELS:
		var e := _enemy(level)
		var hp := Formulas.encounter_hp(e.hp, level, &"historia", false)
		ok(hp < Formulas.encounter_hp(e.hp, level, &"normal", false), "orden de dificultades")
		for name: String in BUILDS:
			var r := _simulate(BUILDS[name], level, BUILDS[name].attr)
			var seconds: float = hp / r.dps
			var hits: float = r.hits / Formulas.DIFF_DAMAGE_TAKEN[&"historia"]
			ok(seconds >= TTK.x and seconds <= 7.5 and hits >= 5.0, "%s nv%d historia %.2fs %.1f golpes" % [name, level, seconds, hits])

func test_ttk_survival_mana_and_spread() -> void:
	var table := ""
	for level in LEVELS:
		var lo := INF
		var hi := 0.0
		for name: String in BUILDS:
			var r := _simulate(BUILDS[name], level, BUILDS[name].attr)
			var tag := "%s nv%d" % [name, level]
			table += "%s ttk=%.2f golpes=%.1f maná=%.0f/%.0f\n" % [tag, r.ttk, r.hits, r.spend, r.mana]
			ok(r.ttk >= TTK.x and r.ttk <= TTK.y, "%s TTK %.2f" % [tag, r.ttk])
			ok(r.hits >= HITS.x and r.hits <= HITS.y, "%s aguanta %.1f golpes" % [tag, r.hits])
			ok(r.spend <= r.mana, "%s maná %.0f > %.0f en %d s" % [tag, r.spend, r.mana, WINDOW])
			lo = minf(lo, r.dps)
			hi = maxf(hi, r.dps)
		ok(hi / lo <= MAX_RATIO, "nv%d: la mejor build pega %.2f veces la peor" % [level, hi / lo])
	if OS.get_cmdline_user_args().has("tabla"):
		print(table)

func test_no_mandatory_attribute() -> void:
	for name: String in BUILDS:
		var b: Dictionary = BUILDS[name]
		for drop: String in b.attr:
			var attr: Dictionary = b.attr.duplicate()
			var share: float = attr[drop]
			attr.erase(drop)
			for a: String in attr:
				attr[a] += share / attr.size()
			for level: int in [10, 35, 70, 100]:
				var r := _simulate(b, level, attr)
				ok(r.ttk <= TTK.y * 1.6 and r.hits >= HITS.x, "%s sin %s nv%d: ttk %.2f golpes %.1f" % [name, drop, level, r.ttk, r.hits])

func test_minutes_per_level() -> void:
	for level in range(1, 11):
		var e := _enemy(level)
		var ttk: float = _simulate(BUILDS.tormenta_glacial, level, BUILDS.tormenta_glacial.attr).ttk
		var kills := ceilf(float(Formulas.xp_to_next(level)) / Formulas.enemy_xp(e.xp, level))
		var minutes := kills * (ttk + TRAVEL) / 60.0 + (3.0 if level == 1 else 0.0)
		ok(minutes >= 4.0 and minutes <= 14.0, "nv%d: %.1f min" % [level, minutes])

func test_gold_income_vs_prices() -> void:
	var table := Database.get_def(&"loot", &"valle") as LootTable
	var per_kill := (table.gold_min + table.gold_max) * 0.5
	for level in LEVELS:
		var income := per_kill * Formulas.price_level_mult(level)
		var kills := Formulas.buy_price(&"magico", level) / income
		ok(kills >= 8.0 and kills <= 40.0, "nv%d: un mágico cuesta %.0f muertes" % [level, kills])
		var potion := Formulas.buy_price(&"comun", level, (Database.get_def(&"item", &"pocion_vida") as ItemDefinition).value)
		ok(potion / income >= 1.0 and potion / income <= 10.0, "nv%d: poción %.1f muertes" % [level, potion / income])
	# Fabricar y vender nunca da ganancia sobre comprar los materiales.
	for r: RecipeDefinition in Database.all(&"recipe"):
		if r.output_item == &"" or r.input_item != &"":
			continue
		var d := Database.get_def(&"item", r.output_item) as ItemDefinition
		var cost := 0
		for res: StringName in r.cost:
			cost += Formulas.RESOURCE_PRICE[res] * r.cost[res]
		var sale := Formulas.sell_price(Formulas.buy_price(r.output_rarity, 1, d.value)) * r.output_count
		ok(sale < cost, "receta %s: vende %d, cuesta %d" % [r.id, sale, cost])

func test_talent_trees() -> void:
	for school: String in ["piromancia", "criomancia", "electromancia", "nigromancia", "arcana", "gravitomancia", "arsenal"]:
		var list: Array = Database.all(&"talent").filter(func(t: TalentDefinition) -> bool: return t.school == StringName(school))
		ok(list.size() >= 9 and list.size() <= 10, school + " cantidad")
		GameSession.new_game(0, "Árbol", &"normal")
		GameSession.character.talent_points = 99
		var progress := true
		while progress:
			progress = false
			for t: TalentDefinition in list:
				if TalentService.learn(t.id) == &"":
					progress = true
		var capstone := list.filter(func(t: TalentDefinition) -> bool: return t.tier == 4)
		ok(capstone.size() == 1 and TalentService.rank(capstone[0].id) == 1, school + " capstone alcanzable")
		var groups := {}
		for t: TalentDefinition in list:
			if t.exclusive_group != &"":
				groups[t.exclusive_group] = true
			ok(not t.stats_per_rank.is_empty() or not t.pct_per_rank.is_empty() or not t.flags.is_empty(), t.id + " sin efecto")
		ok(groups.size() >= 2, school + " exclusiones")

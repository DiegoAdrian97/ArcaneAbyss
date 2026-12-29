extends "res://tests/test_case.gd"
## Talentos por clase: cada una ve lo suyo, llega al final de cada árbol, cada flag cambia algo y los puntos vuelven.

const ROLES := ["Guerrero", "Asesino", "Ninja", "Arcano", "Mentalista", "Druida"]
## Flags que resuelven la magia y el combate, no TalentHooks.
const OUTSIDE := ["golpe_runico", "verdugo", "sifon_escudo", "onda_invierno", "pira_contagiosa", "sobrecarga_estatica"]

func _hero(role: String) -> CharacterState:
	GameSession.new_game(0, "T", &"normal")
	var c := GameSession.character
	c.hero_class = role
	c.level = 100
	c.talent_points = 99
	return c

func _list(tree_: StringName) -> Array:
	return Database.all(&"talent").filter(func(t: TalentDefinition) -> bool: return t.school == tree_ and t.resource_path != "")

func test_each_class_sees_only_its_trees() -> void:
	for role: String in ROLES:
		_hero(role)
		var mine: Array = TalentService.trees_for(role)
		ok(mine.size() == (4 if role == "Arcano" else 3), role + " árboles")
		for t: TalentDefinition in Database.all(&"talent").filter(func(d: TalentDefinition) -> bool: return d.resource_path != ""):
			if t.school not in mine:
				eq(TalentService.learn(t.id), &"otra_clase", role + " " + t.id)

func test_every_tree_can_be_finished() -> void:
	for role: String in ROLES:
		for tree_: StringName in TalentService.trees_for(role):
			_hero(role)
			var list := _list(tree_)
			eq(list.size(), 10, "%s cantidad" % tree_)
			var progress := true
			while progress:
				progress = false
				for t: TalentDefinition in list:
					if TalentService.learn(t.id) == &"":
						progress = true
			var own := 0
			for t: TalentDefinition in list:
				if t.tier == 4:
					eq(TalentService.rank(t.id), 1, "%s final" % tree_)
				if not t.flags.is_empty():
					own += 1
				ok(t.motif != &"" and UiGlyphs.MOTIFS.has(t.motif), t.id + " sin dibujo")
				ok(not t.flags.is_empty() or not t.stats_per_rank.is_empty(), t.id + " sin efecto")
			ok(own >= 5, "%s solo %d con efecto propio" % [tree_, own])

func test_every_flag_has_a_hook() -> void:
	var used := {}
	for role: String in ROLES:
		for tree_: StringName in TalentService.trees_for(role):
			for t: TalentDefinition in _list(tree_):
				for f: StringName in t.flags:
					used[f] = role
					ok(TalentHooks.HOOKS.has(f) or LegendaryHooks.HOOKS.has(f) or String(f) in OUTSIDE, "%s sin gancho" % f)
	for f: StringName in TalentHooks.HOOKS:
		ok(used.has(f), "%s no lo da nadie" % f)
	# Las técnicas y efectos que nombra cada gancho existen en la clase que lo tiene.
	for f: StringName in TalentHooks.HOOKS:
		var r: Dictionary = TalentHooks.HOOKS[f]
		if not used.has(f) or not (r.has("t") or r.has("e")):
			continue
		var role: String = used[f]
		var found := false
		for i in SpellFactory.Kit.LEVELS.size():
			var tech: String = SpellFactory.Kit.row(role, i)[6]
			var effect: String = SpellFactory.Kit.SKILLS[role][i][4]
			if (not r.has("t") or tech in r.t) and (not r.has("e") or effect in r.e):
				found = true
		ok(found, "%s habla de una técnica que %s no tiene" % [f, role])

## Cada gancho, con las condiciones servidas, cambia un número, la vida, el recurso, la barrera o un estado.
func test_every_hook_changes_something() -> void:
	for f: StringName in TalentHooks.HOOKS:
		var r: Dictionary = TalentHooks.HOOKS[f]
		reset_game()
		var me := actor(Combatant.Faction.PLAYER, 1000.0)
		var foe := actor(Combatant.Faction.ENEMY, 1000.0, Vector3(1, 0, 0))
		var near := actor(Combatant.Faction.ENEMY, 1000.0, Vector3(2, 0, 0))
		me.stats.add_mod(&"prueba", &"poder_magico", 10.0)
		me.health = 250.0 if r.has("me_low") else 500.0
		me.mana = 100.0 if r.has("full") else 10.0
		me.shield = 5.0 if r.has("shield") else 0.0
		for id: StringName in (r.get("foe", []) as Array).slice(0, 1):
			foe.statuses[id] = {"time": 5.0, "potency": 1.0, "acc": 0.0}
		if r.has("mark"):
			foe.procs[r.mark] = 10.0
		if r.has("proc"):
			me.procs[r.proc] = 10.0
		foe.health = 100.0 if r.has("low") else 1000.0
		var s := SpellSpec.new()
		s.technique = (r.t as Array)[0] if r.has("t") else "slash"
		s.effect = (r.e as Array)[0] if r.has("e") else ""
		s.element = (r.el as Array)[0] if r.has("el") else &"arcano"
		s.damage = 100.0
		s.shield = 100.0
		s.cooldown = 10.0
		s.radius = 3.0
		s.stealth = 4.0
		var tags: Array[StringName] = []
		if r.has("tag"):
			tags.append(r.tag)
		var hit := HitInfo.make(me, 10.0, &"fisico", tags)
		if not r.has("form"):
			ok(TalentHooks.matches(r, me, s, foe, hit, true), "%s no se cumple" % f)
		var caster := SpellCaster.new()
		me.get_parent().add_child(caster)
		caster.combatant = me
		caster.cooldowns[&"x"] = 8.0
		var before := _snapshot(me, near, s, caster)
		match String(r.on):
			"hit":
				ok(r.dmg > 0.0, "%s sin daño" % f)
				continue
			"taken":
				ok(r.less > 0.0, "%s sin reducción" % f)
				continue
			"cast":
				TalentHooks.shape(f, s)
				TalentHooks._act(f, caster, s)
			_:
				TalentHooks._act(f, caster, s, foe if r.on == "kill" else null)
		ok(_snapshot(me, near, s, caster) != before, "%s no cambia nada" % f)
		GameSession.buffs.clear()

func reset_game() -> void:
	cleanup()
	GameSession.new_game(0, "T", &"normal")

func _snapshot(me: Combatant, near: Combatant, s: SpellSpec, caster: SpellCaster) -> String:
	return str([me.health, me.mana, me.shield, me.procs.get(&"velo_ninja", 0.0), GameSession.buffs.size(), near.health,
		s.damage, s.shield, s.cooldown, s.radius, s.count, s.jumps, s.stealth, s.statuses.size(), caster.cooldowns[&"x"]])

func test_hooks_change_real_damage() -> void:
	_hero("Asesino")
	var me := actor(Combatant.Faction.PLAYER, 1000.0)
	var foe := actor(Combatant.Faction.ENEMY, 1000.0, Vector3(1, 0, 0))
	foe.apply_status(&"envenenado", 5.0, 1.0, me)
	var hit := HitInfo.make(me, 100.0, &"fisico")
	eq(TalentHooks.boost(me, foe, hit), 1.0, "sin talento")
	eq(TalentHooks.taken(foe, me, hit, 100.0), 100.0, "sin talento, recibido")
	me.stats.add_flag(&"prueba", &"t_alquimia_conc")
	me.stats.add_flag(&"prueba", &"t_alquimia_debil")
	eq(TalentHooks.boost(me, foe, hit), 1.2, "concentrado")
	eq(TalentHooks.taken(foe, me, hit, 100.0), 85.0, "brazos flojos")

func test_old_saves_get_their_points_back_once() -> void:
	var c := _hero("Guerrero")
	c.talent_points = 2
	c.talents = {&"piromancia_yesca": 5, &"nigromancia_pastor": 3, &"arsenal_aguante": 2, &"ya_no_existe": 1}
	eq(TalentService.refund_foreign(), 9, "devueltos")
	eq(c.talent_points, 11, "libres")
	eq(TalentService.rank(&"arsenal_aguante"), 2, "lo propio queda")
	eq(TalentService.refund_foreign(), 0, "una sola vez")

func test_screens_only_show_what_the_class_uses() -> void:
	_hero("Guerrero")
	eq(TalentService.elements_of("Guerrero").size(), 0, "sin elementos")
	eq(TalentService.elements_of("Arcano").size(), 5, "arcano")
	var help: Array = load("res://src/ui/ayuda.gd").tabs().map(func(t: Dictionary) -> String: return t.id)
	ok("elementos" not in help and "formas" not in help and "modificadores" not in help, "ayuda de Guerrero: %s" % str(help))
	for role: String in ROLES:
		_hero(role)
		for id: String in ["talentos", "elementos", "ayuda", "personaje"]:
			var screen: UiScreen = load("res://src/ui/%s.gd" % id).new()
			screen.setup({})
			tree.root.add_child(screen)
			ok(screen.get_child_count() > 0, "%s %s" % [role, id])
			for t: TalentDefinition in (screen.talents() if id == "talentos" else []):
				screen._show(t.id)
			screen.free()

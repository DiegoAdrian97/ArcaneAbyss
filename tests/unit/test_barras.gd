extends "res://tests/test_case.gd"
## Barras de técnicas, configuraciones guardadas y daño por técnica.

const Kit := preload("res://src/magic/class_kit.gd")


func _hero(role := "Arcano", level := 40) -> CharacterState:
	var c := GameSession.character
	c.hero_class = role
	c.level = level
	GameSession.rebuild_stats()
	return c


func test_un_lugar_por_tecnica() -> void:
	var n := CharacterState.BAR_COUNT * CharacterState.BAR_SIZE
	eq(n, Kit.SKILLS["Arcano"].size(), "treinta lugares, treinta técnicas")
	var slots := {}
	var binds := {}
	for i in n:
		slots[CharacterState.slot_at(i)] = true
		var bind := String(SettingsService.ACTIONS[CharacterState.action_at(i)])
		ok(bind != "" and not binds.has(bind), "%s: tecla propia" % CharacterState.action_at(i))
		binds[bind] = true
	eq(slots.size(), n, "sin repetir")
	for action: StringName in SettingsService.ACTIONS:
		ok(SettingsService.conflict(action, SettingsService.ACTIONS[action]) == &"" or action in [&"correr", &"esquivar"], "%s libre" % action)
	for bit in 24: # montado y construyendo tampoco se lanzan
		ok(Riding.FIGHT & (1 << 18 + bit) != 0 and BuildMode.BLOCKED & (1 << 18 + bit) != 0, "bit %d bloqueado" % bit)


func test_esquiva_al_toque() -> void:
	var c := _hero("Ninja", 40)
	var input := PlayerInput.new()
	c.loadout = {&"q": Kit.key("Ninja", 0), CharacterState.slot_at(6): Kit.key("Ninja", 1)}
	ok(not input._shift_skills(), "sin técnicas con Shift, no espera")
	c.loadout[CharacterState.slot_at(29)] = Kit.key("Ninja", 2)
	ok(input._shift_skills(), "con una, distingue el toque del acorde")
	input.free()


func test_guardar_y_cambiar() -> void:
	var c := _hero("Guerrero", 30)
	c.talent_points = 10
	var tree: StringName = TalentService.trees_for("Guerrero")[0]
	var first := Database.all(&"talent").filter(func(t: TalentDefinition) -> bool: return t.school == tree and t.tier == 0 and t.requires.is_empty())
	c.loadout = {&"q": Kit.key("Guerrero", 0), &"barra_2_e": Kit.key("Guerrero", 5)}
	Kit.select_path("Berserker")
	TalentService.learn(first[0].id)
	eq(ConfigService.save_new("Daño"), &"", "guarda")
	Kit.select_path("Centinela")
	TalentService.set_all({first[1].id: 1})
	c.loadout = {&"q": Kit.key("Guerrero", 2)}
	ConfigService.save_new("")
	eq(c.configs[1][&"nombre"], "Configuración 2", "nombre por defecto")
	eq(ConfigService.use(0), &"", "cambia")
	eq(c.loadout, {&"q": Kit.key("Guerrero", 0), &"barra_2_e": Kit.key("Guerrero", 5)}, "las barras")
	eq(c.combat_path, "Berserker", "la rama")
	eq(TalentService.rank(first[0].id), 1, "los talentos")
	eq(TalentService.rank(first[1].id), 0, "sin los de la otra")
	eq(c.talent_points, 9, "no se regalan puntos")
	GameSession.in_combat = true
	eq(ConfigService.use(1), &"en_combate", "en combate no")
	eq(c.combat_path, "Berserker", "y no cambia nada")
	GameSession.in_combat = false
	eq(ConfigService.next(), &"", "con la tecla")
	eq(c.config, 1, "pasa a la otra")
	var back := CharacterState.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	eq(back.configs.size(), 2, "se guardan con la partida")
	GameSession.character = back
	GameSession.rebuild_stats()
	eq(ConfigService.use(0), &"", "y sirven al cargar")
	eq(back.loadout.get(&"barra_2_e"), Kit.key("Guerrero", 5), "enteras")
	ConfigService.remove(0)
	eq(back.config, -1, "borrar la puesta")
	for i in 12:
		ConfigService.save_new()
	eq(back.configs.size(), ConfigService.MAX, "tope")


func test_dano_por_tecnica() -> void:
	var c := _hero()
	var me := Combatant.new()
	var total := {}
	var log := DamageLog.new()
	var spec := SpellFactory.build("fuego", "proyectil", String(Kit.key("Arcano", 0)).get_slice(".", 2))
	var hit := HitInfo.make(me, 50.0, &"fuego")
	hit.spell = spec
	var r := HitResult.new()
	r.final = 50.0
	r.crit = true
	log.note(hit, r, me, total)
	r.crit = false
	r.killed = true
	r.final = 30.0
	log.note(hit, r, me, total)
	var burn := HitInfo.make(me, 5.0, &"fuego", [&"dot"])
	burn.origin_spell = spec.key
	r.killed = false
	r.final = 20.0
	log.note(burn, r, me, total)
	var sword := HitInfo.make(me, 5.0, &"fisico", [&"arma", &"melee"])
	log.note(sword, r, me, total)
	eq(log.fight[spec.key], {&"dano": 100.0, &"golpes": 3, &"criticos": 1, &"mayor": 50.0, &"bajas": 1}, "la quemadura cuenta para su técnica")
	eq(DamageLog.ranking(log.fight)[0][0], spec.key, "la que más, primera")
	eq(log.fight[DamageLog.WEAPON][&"dano"], 20.0, "el arma, aparte")
	log.end_fight()
	ok(not log.fight.is_empty(), "la última pelea se puede mirar")
	log.note(sword, r, me, total)
	eq(log.fight.size(), 1, "la siguiente arranca de cero")
	eq(total[DamageLog.WEAPON][&"golpes"], 2, "el total sigue")
	c.damage_log = total
	eq(CharacterState.from_dict(JSON.parse_string(JSON.stringify(c.to_dict()))).damage_log[spec.key][&"dano"], 100.0, "se guarda")
	me.free()


func test_pantallas() -> void:
	var c := _hero("Ninja", 40)
	c.loadout = {&"q": Kit.key("Ninja", 0)}
	ConfigService.save_new("Una")
	c.damage_log = {Kit.key("Ninja", 0): {&"dano": 1234.0, &"golpes": 4, &"criticos": 1, &"mayor": 500.0, &"bajas": 1}}
	GameSession.damage.fight = c.damage_log
	for tab: String in ["configuraciones", "estadisticas"]:
		var s := (load("res://scenes/ui/grimorio.tscn") as PackedScene).instantiate() as UiScreen
		s.setup({"tab": tab})
		tree.root.add_child(s)
		match tab:
			"configuraciones":
				ok(s.find_child("config_usar_0", true, false) != null, "se puede usar")
			"estadisticas":
				ok(s.find_child("tabla_dano", true, false) != null, "tabla")
		s.free()

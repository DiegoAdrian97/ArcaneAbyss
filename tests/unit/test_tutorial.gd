extends "res://tests/test_case.gd"
## Despertar y pruebas de clase: cada paso se cumple con las señales del juego y nada prestado queda puesto.

const Trials := preload("res://src/world/tutorial/trials.gd")
const KIT := preload("res://src/magic/class_kit.gd")

var _p: Player
var _trial: ClassTrial

func _setup(role: String) -> void:
	UiManager.close_all() # otra prueba puede haber dejado una pantalla abierta
	cleanup()
	GameSession.new_game(0, "Prueba", &"normal")
	GameSession.character.hero_class = role
	_p = (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(_p)
	_nodes.append(_p)
	_p.combatant.hero_class = role
	GameSession.player = _p
	_trial = ClassTrial.new()
	tree.root.add_child(_trial)
	_nodes.append(_trial)

func _gear() -> Dictionary:
	var out := {}
	for slot: Variant in GameSession.character.equipment:
		out[slot] = (GameSession.character.equipment[slot] as ItemInstance).uid
	return out

func _foe(i: int = 0) -> Enemy:
	return _trial.foes[i % _trial.foes.size()]

func _spec(idx: int) -> SpellSpec:
	var s := SpellSpec.new()
	s.role = GameSession.character.hero_class
	s.key = KIT.key(s.role, idx)
	return s

func _damage(target: Combatant, source: Combatant, tags: Array[StringName] = [], spell: SpellSpec = null,
		element: StringName = &"fisico", flags: Dictionary = {}) -> void:
	var hit := HitInfo.make(source, 5.0, element, tags)
	hit.spell = spell
	var r := HitResult.new()
	r.final = 5.0
	for k: String in flags:
		r.set(k, flags[k])
	EventBus.actor_damaged.emit(target, hit, r)

## Hace una vez lo que pide `kind`, como lo avisaría el juego.
func _do(kind: String, i: int) -> void:
	var me := _p.combatant
	var parts := kind.split(":")
	match parts[0]:
		"grimorio": _trial._on_screen(&"grimorio")
		"equip_q":
			GameSession.character.loadout[&"q"] = KIT.key(GameSession.character.hero_class, 0)
			EventBus.loadout_changed.emit()
		"block", "dodge", "shielded", "endure":
			var flag: String = {"block": "blocked", "dodge": "dodged", "shielded": "absorbed", "endure": "final"}[parts[0]]
			_damage(me, _foe().combatant, [], null, &"fisico", {flag: 5.0 if flag in ["absorbed", "final"] else true})
		"decoy":
			me.procs[&"velo_ninja"] = me.clock + 1.0
			_damage(me, _foe().combatant, [], null, &"fisico", {"dodged": true})
			me.procs.erase(&"velo_ninja")
		"dash": _p.dodged.emit()
		"kill": EventBus.actor_died.emit(_foe(i).combatant, HitInfo.make(me, 1.0))
		"cast", "move": EventBus.spell_cast.emit(_spec(int(parts[1]) if parts.size() > 1 else 0), me)
		"chain":
			for idx: int in _trial.step().seq:
				EventBus.spell_cast.emit(_spec(idx), me)
		"heal": EventBus.combat_event.emit({"type": "heal", "src": me.uid, "dst": _trial.villagers[0].combatant.uid})
		"selfheal": EventBus.combat_event.emit({"type": "heal", "src": me.uid, "dst": me.uid})
		"form":
			_p.discipline.form = "Oso"
			_trial.tick(0.2)
			_p.discipline.form = ""
		"charged": _trial._event(["charged"]) # la carga sale de la tecla sostenida
		"sneak":
			_p.global_position = _trial._goal
			_trial.tick(0.2)
		"take": (_trial._extras[0] as Interactable)._use(_p)
		"tech", "effect", "elem", "basic":
			var s := _spec(0)
			s.basic = parts[0] == "basic"
			s.technique = parts[1] if parts[0] == "tech" else ""
			s.effect = parts[1] if parts[0] == "effect" else ""
			_damage(_foe(i).combatant, me, [], s, StringName(parts[1]) if parts[0] == "elem" else &"arcano")
		"status":
			var target := _foe(i).combatant
			target.statuses[StringName(parts[1])] = {}
			_damage(target, me)
			target.statuses.erase(StringName(parts[1]))
		_:
			var target := _foe(i).combatant
			if kind == "counter":
				_do("block", i)
			elif kind == "interrupt":
				target.body().set_meta(&"atacando", true)
			elif kind == "vital":
				target.procs[&"vital"] = target.clock + 5.0
			elif kind == "sombras":
				me.procs[&"velo_ninja"] = me.clock + 1.0
			var tags: Array[StringName] = []
			tags.append(StringName(kind) if kind in ["remate", "dominio"] else &"arma")
			_damage(target, me, tags)
			me.procs.erase(&"velo_ninja")

func _play() -> void:
	var guard := 0
	while _trial.lesson != "" and guard < 200:
		var s := _trial.step()
		var kinds: Array = s.cond if s.cond is Array else [s.cond]
		_do(String(kinds[_trial.progress % kinds.size()]), _trial.progress)
		guard += 1

func test_every_class_can_finish_and_keeps_its_gear() -> void:
	for role: String in Trials.TRIALS:
		_setup(role)
		var before := _gear()
		_trial.command(&"empezar")
		ok(QuestService.guide.contains(Trials.TRIALS[role].title), role + " muestra la indicación")
		_play()
		eq(_trial.lesson, "", role + " termina en el paso %d" % _trial.index)
		ok(GameSession.flag(&"prueba_hecha", false), role + " hecha")
		ok(not GameSession.world.flags.has(ClassTrial.LOAN), role + " sin préstamo")
		for slot: Variant in before:
			eq(_gear().get(slot), before[slot], role + " recupera " + String(slot))
		eq(_gear().size(), before.size(), role + " ranuras")
		var prize: StringName = Trials.TRIALS[role].prize
		ok(GameSession.character.inventory.any(func(it: ItemInstance) -> bool: return it.base_id == prize), role + " premio")
		eq(QuestService.guide, "", role + " limpia la indicación")

func test_skip_returns_loans_and_cleans() -> void:
	for role: String in Trials.TRIALS:
		_setup(role)
		var before := _gear()
		_trial.command(&"empezar")
		_trial.command(&"omitir")
		eq(_trial.foes.size() + _trial.villagers.size(), 0, role + " sin restos")
		eq(_p.combat.loan, &"", role + " habilidades propias")
		eq(_gear(), before, role + " mismo equipo")
		ok(not GameSession.world.flags.has(ClassTrial.LOAN) and not GameSession.flag(&"prueba_activa", false), role)

func test_loan_never_survives_a_screen_death_or_reload() -> void:
	_setup("Guerrero")
	_trial.command(&"empezar")
	_trial._enter(9) # mandoble prestado
	eq((GameSession.character.equipment[&"arma_principal"] as ItemInstance).base_id, &"mandoble", "prestado")
	UiManager.screen_opened.emit(&"pausa")
	ok(not GameSession.world.flags.has(ClassTrial.LOAN), "con una pantalla abierta no queda prestado")
	UiManager.screen_closed.emit(&"pausa")
	ok(GameSession.world.flags.has(ClassTrial.LOAN), "al cerrar vuelve")
	ClassTrial.restore_loan() # lo que hace la carga de una partida
	ok(not GameSession.character.equipment.has(&"arma_principal"), "carga devuelve")
	_trial._retry("x")
	eq(_trial.index, 9, "morir repite el mismo paso")

func test_branch_lesson_gives_diploma_once() -> void:
	for role: String in Trials.TRIALS:
		_setup(role)
		var path: String = KIT.PATHS[role][0]
		GameSession.character.level = 20
		GameSession.character.combat_path = path
		var gold := GameSession.resource(&"oro")
		eq(ClassTrial.branch_pending(), path, role + " pendiente")
		_trial.command(&"rama")
		_play()
		ok(GameSession.flag(StringName("diploma_" + path), false), role + " diploma")
		eq(GameSession.resource(&"oro"), gold + 100, role + " oro")

func test_despertar_counts_what_you_already_did() -> void:
	for role: String in Trials.TRIALS:
		cleanup()
		GameSession.new_game(0, "Prueba", &"normal")
		GameSession.character.hero_class = role
		QuestService.check_auto_start()
		for a: StringName in [&"agarrar", &"hablar", &"mover"]:
			QuestService.notify(&"tutorial_action", a)
		var gear := GameSession.character.equipment
		eq((gear[&"arma_principal"] as ItemInstance).base_id, LootService.PREFERRED[role], role + " arma en la mano")
		if role == "Asesino":
			eq((gear[&"arma_secundaria"] as ItemInstance).base_id, &"daga_hierro", "dos dagas")
		QuestService.notify(&"tutorial_action", &"mirar")
		eq(QuestService.current_step(&"m1_despertar").id, &"salir", role + " solo queda salir")
		QuestService.notify(&"reach", &"casa_ysra_patio")
		eq(QuestService.state(&"m1_despertar"), &"completada", role)

func test_old_saves() -> void:
	GameSession.character.quests[&"m1_despertar"] = {&"state": &"activa", &"step": 8, &"progress": 0}
	QuestService.check_auto_start()
	eq(QuestService.state(&"m1_despertar"), &"completada", "con el arma en la mano ya está")
	GameSession.new_game(0, "Prueba", &"normal")
	GameSession.character.quests[&"m1_despertar"] = {&"state": &"activa", &"step": 3, &"progress": 0}
	QuestService.check_auto_start()
	eq(QuestService.current_step(&"m1_despertar").id, &"hablar", "a medias sigue donde estaba")

func test_repeat_one_step_returns_loan_and_keeps_progress() -> void:
	_setup("Guerrero")
	var before := _gear()
	GameSession.set_flag(&"prueba_paso", 2)
	_trial.repetir(9) # mandoble prestado
	eq((GameSession.character.equipment[&"arma_principal"] as ItemInstance).base_id, &"mandoble", "presta")
	_play()
	eq(_trial.lesson, "", "termina con ese paso")
	eq(_gear(), before, "devuelve")
	ok(not GameSession.world.flags.has(ClassTrial.LOAN) and not GameSession.flag(&"prueba_hecha", false), "sin premio")
	eq(GameSession.flag(&"prueba_paso"), 2, "no toca el progreso")

## tick() tiene que correr en cualquier paso: hay condiciones de texto y de lista.
func test_tick_runs_on_every_step_of_every_class() -> void:
	for role: String in Trials.TRIALS:
		_setup(role)
		_trial.command(&"empezar")
		for i in _trial.steps.size():
			_trial._enter(i)
			_trial._time = 1.0
			_trial.tick(0.2)
			ok(_trial.lesson == role, "%s paso %d" % [role, i])
			ok(ClassTrial._is(_trial.step(), "form") == (str(_trial.step().cond) == "form"), "%s paso %d cond" % [role, i])

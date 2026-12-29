extends "res://tests/test_case.gd"
## Parte de magia: controles mentales, incendio, maestría, presupuesto de partículas y remates.

const ClassAction := preload("res://src/player/class_action.gd")

func _spec(element: StringName, catalyst: StringName = &"") -> SpellSpec:
	var s := SpellSpec.new()
	s.element = element
	s.catalyst = catalyst
	s.damage = 20.0
	return s

func _foe(id := &"esbirro_oseo", pos := Vector3.ZERO) -> Enemy:
	var e := EnemyFactory.spawn(id, 1, pos, {"parent": tree.root})
	e.process_mode = Node.PROCESS_MODE_DISABLED
	_nodes.append(e)
	return e

func test_each_illusion_has_its_control() -> void:
	eq(MindEffect.kind_of("Espejo de miedo"), MindEffect.FEAR, "miedo")
	eq(MindEffect.kind_of("Duda"), MindEffect.CONFUSION, "confusión")
	eq(MindEffect.kind_of("Falso enemigo"), MindEffect.HALLUCINATION, "alucinación")
	ok(MindEffect.symbol(MindEffect.FEAR) != MindEffect.symbol(MindEffect.CONFUSION), "símbolos distintos")

func test_fear_shrinks_and_flees_and_restores() -> void:
	var caster := actor(Combatant.Faction.PLAYER, 100.0, Vector3(0, 0, 3))
	var e := _foe()
	var fx := MindEffect.apply(e, MindEffect.FEAR, caster)
	ok(fx != null and e.controlled(), "controlado")
	fx.step(0.1)
	ok(e._phantom.z < e.global_position.z - 1.0, "huye del que lo asustó")
	if e.model:
		ok(e.model.transform.basis.get_scale().y < 1.0 * e.def.model_scale, "encogido")
	e.combatant.clock = e._mind_until
	fx.step(0.1)
	ok(fx.is_queued_for_deletion(), "se va al terminar")

func test_hallucination_shows_doubles() -> void:
	var e := _foe()
	var fx := MindEffect.apply(e, MindEffect.HALLUCINATION, null)
	eq(fx._ghosts.size(), 3, "tres dobles")
	fx._end()
	eq(MindEffect._doubles, 0, "no quedan contados")

func test_wind_and_fire_spread_and_go_out() -> void:
	GameSession.world.weather = &"despejado"
	var w := Wildfire.ignite(Vector3.ZERO, Vector3.FORWARD, 3.0)
	ok(w != null, "prende")
	eq(w.cells.size(), 3, "tres franjas")
	for i in 100:
		w.step(0.1)
		ok(w.cells.size() <= Wildfire.CAP, "con tope")
		if i == 12:
			ok(w.cells.keys().any(func(k: Vector2i) -> bool: return k.y < -1), "avanza con el viento")
	ok(w.is_queued_for_deletion(), "se consume")
	var again := Wildfire.ignite(Vector3(30, 0, 0), Vector3.FORWARD, 3.0)
	again.douse(Vector3(30, 0, 0), 6.0)
	eq(again.cells.size(), 0, "el hielo lo apaga")
	GameSession.world.weather = &"lluvia"
	ok(Wildfire.ignite(Vector3(60, 0, 0), Vector3.FORWARD, 3.0) == null, "con lluvia no prende")
	GameSession.world.weather = &"despejado"

func test_mastery_levels_and_warning() -> void:
	eq(SpellFactory.Kit.rank_at(1, 0), 0, "sin maestría")
	eq(SpellFactory.Kit.rank_at(11, 0), 1, "primera a los 10 niveles")
	ok(not SpellCaster.mastery_news("Arcano", 11).is_empty(), "avisa al subir")

func test_particle_budget_drops_the_least_important() -> void:
	VfxParticles._live.clear()
	var far := Node3D.new()
	var mine := VfxNode.new()
	mine.mine = true
	tree.root.add_child(far)
	tree.root.add_child(mine)
	_nodes.append(far)
	_nodes.append(mine)
	var cap := VfxParticles.caps(VfxLib.particle_factor())
	for i in cap.x + 10:
		VfxParticles.add(far, &"glints", &"hielo")
	ok(VfxParticles._live.size() <= cap.x, "tope de emisores")
	var own := VfxParticles.add(mine, &"glints", &"hielo")
	ok(own.emitting, "lo del jugador entra igual")

func test_every_class_can_finish_a_vulnerable_foe() -> void:
	for role: String in ["Guerrero", "Asesino", "Ninja", "Arcano", "Mentalista", "Druida"]:
		ok(ClassAction.FINISHERS.has(role), "remate de " + role)
	var me := actor(Combatant.Faction.PLAYER)
	var foe := actor(Combatant.Faction.ENEMY, 100.0)
	ok(not ClassAction.vulnerable(foe), "sano no")
	foe.health = 20.0
	ok(ClassAction.vulnerable(foe), "casi muerto sí")
	ok(ClassAction.finish_damage(me, foe) >= foe.health, "lo liquida")

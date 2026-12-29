extends "res://tests/test_case.gd"

func test_advanced_sequences() -> void:
	var caster := _scene()
	GameSession.character.hero_class = "Arcano"
	GameSession.character.level = 40
	caster.combatant.hero_class = "Arcano"
	for i in 6:
		var spec := _spec(SpellFactory.Kit.key("Arcano", i), caster)
		caster._prepare_combo(spec)
		eq(GameSession.buffs.has(&"cadencia"), i >= 2, "cadena corta")
		eq(GameSession.buffs.has(&"impulso"), i == 5, "cadena de velocidad")
	ok(SpellFactory.Kit.passives("Arcano", 9).is_empty(), "sin adelantar pasiva")
	eq(SpellFactory.Kit.passives("Arcano", 20).size(), 2, "dos pasivas")

func test_druid_support() -> void:
	var caster := _scene()
	var c := caster.combatant
	GameSession.character.hero_class = "Druida"
	GameSession.character.level = 20
	c.hero_class = "Druida"
	caster.free_mode = true
	SpellFactory.Kit.select_path("Curación y Soporte")
	var friend := _dummy(Vector3.RIGHT)
	friend.faction = P
	friend.health = 100
	friend.apply_status(&"envenenado", 4, 1, c)
	_cast(caster, _spec(SpellFactory.Kit.key("Druida", 1), caster))
	ok(friend.health > 100 and not friend.has_status(&"envenenado"), "cura y purifica al aliado")

func test_reactions() -> void:
	var caster := _scene()
	var c := caster.combatant
	var i := 0
	for pair in CombatResolver.PAIRS:
		var foe := _dummy(Vector3.RIGHT * i * 12.0)
		i += 1
		for tag in pair.slice(0, 2):
			var s := SpellSpec.new()
			s.key = &"test"
			s.element = tag if SpellFactory.ELEMENTS.has(tag) else &"fisico"
			s.damage = 10
			if tag in [&"agua", &"viento"]:
				s.catalyst = tag
			if tag == &"ilusion":
				s.effect = "illusion"
			if tag in [&"sangrado", &"veneno"]:
				s.statuses.append({"id": &"sangrado" if tag == &"sangrado" else &"envenenado", "seconds": 4, "potency": 1})
			var h := s.make_hit(c)
			if tag == &"pesado":
				h.tags.append(&"pesado")
			foe.receive(h)
		ok(foe.procs.has(&"reaction_cd"), "reacción " + String(pair[2]))
		if pair[2] == &"congelacion":
			ok(foe.has_status(&"congelado"), "congela")
	_sim(0.6)

func test_resource_classes() -> void:
	var caster := _scene()
	var c := caster.combatant
	var foe := _dummy(Vector3.FORWARD)
	for role in ["Guerrero", "Druida", "Asesino", "Ninja", "Mentalista", "Arcano"]:
		c.hero_class = role
		c.mana = 0
		c.procs.clear()
		c.stats.add_mod(&"regen_test", &"mana_regen", 3.0)
		CombatResolver.tick(c, 5.0)
		if role in ["Asesino", "Arcano"]:
			ok(c.mana > 0, role)
			continue
		eq(c.mana, 0.0, role)
		if role in ["Guerrero", "Druida"]:
			_enemy_hit(foe, c, 10)
		elif role == "Ninja":
			c.dodge_time = 0.25
			c.receive(HitInfo.make(foe, 10, &"fisico", [&"melee"]))
		else:
			SpellEffects.hit(c, _spec(SpellFactory.Kit.key("Mentalista", 0), caster), foe)
		ok(c.mana > 0, "recupera " + role)

func test_combat_paths() -> void:
	var hero := GameSession.character
	var caster := _scene()
	caster.free_mode = true
	for role: String in SpellFactory.Kit.PATHS:
		hero.hero_class = role
		hero.level = 19
		var choices: Array = SpellFactory.Kit.PATHS[role]
		ok(not SpellFactory.Kit.select_path(choices[0]), "nivel mínimo")
		hero.level = 20
		ok(not SpellFactory.Kit.select_path("Centinela" if role != "Guerrero" else "Sombra"), "clase incorrecta")
		for path: String in choices:
			ok(SpellFactory.Kit.select_path(path), path)
			eq(SpellFactory.Kit.path_for(CharacterState.from_dict(hero.to_dict())), path, "guardar rama")
			var book := (load("res://scenes/ui/grimorio.tscn") as PackedScene).instantiate()
			book.setup({"tab":"ramas"})
			tree.root.add_child(book)
			ok(book.find_children("*", "Button", true, false).size() >= 2, "comparación")
			book.free()
			if role == "Ninja":
				var veil := _spec(SpellFactory.Kit.key(role, 1), caster)
				_cast(caster, veil)
				eq(veil.stealth, 6.0 if path == "Sombra" else 4.0, path)
				if path == "Maestro de ilusiones":
					ok(caster.combatant.procs.has(&"sustitucion"), "doble")

func test_class_progression() -> void:
	for role: String in SpellFactory.Kit.ROLES:
		var c := CharacterState.new()
		c.hero_class = role
		var seen := {}
		for i in 30:
			var k := SpellFactory.Kit.key(role, i)
			seen[k] = true
			c.level = SpellFactory.Kit.LEVELS[i] - 1
			ok(not SpellFactory.Kit.allowed(c, k), "bloqueada " + k)
			c.level += 1
			ok(SpellFactory.Kit.allowed(c, k), "disponible " + k)
			var parts := k.split(".")
			var spec := SpellFactory.build(parts[0], parts[1], parts[2])
			ok(spec.valid and spec.technique != "" and spec.cooldown > 0, spec.name)
			eq(spec.role, role, "pasiva")
			for charge in [true, false]:
				var clip := ViewmodelPoses.gesture(spec, charge)
				var data := ViewmodelPoses.lookup(clip)
				ok(ViewmodelPoses.gestures.has(clip), "gesto propio " + k)
				var hand := "r" if data.has("r") else "l"
				var pose := ViewmodelPoses.sample(data[hand], 0.35, ViewmodelPoses.BASE[&""][hand], false)
				ok(pose[0].is_finite() and pose[1].is_finite(), "pose válida")
		eq(seen.size(), 30, role)
		eq(CharacterState.from_dict(c.to_dict()).hero_class, role, "persistencia")
	eq(SpellFactory.Kit.mastery(100), 1.495, "potencia")

func test_combo_warrior() -> void:
	var caster := _scene()
	caster.free_mode = true
	var c := caster.combatant
	_dummy(Vector3(0, 0, -2))
	_dummy(Vector3(1, 0, -2))
	_cast(caster, _spec(SpellFactory.Kit.key("Guerrero", 0), caster))
	eq(c.procs.get(&"furia"), 2.0, "furia por víctima")
	_cast(caster, _spec(SpellFactory.Kit.key("Guerrero", 4), caster))
	ok(not c.procs.has(&"furia"), "gasta furia")
	var ring := tree.get_first_node_in_group(&"spell_areas") as SpellArea
	ok(ring != null and ring.left > 2.6, "giro extendido")
	if ring:
		c.body().global_position = Vector3.RIGHT
		ring.step(0.1)
		eq(ring.global_position, c.world_position(), "giro móvil")

func test_combo_assassin() -> void:
	var caster := _scene()
	var c := caster.combatant
	c.health = 400
	var a := _dummy(Vector3.FORWARD)
	var b := _dummy(Vector3.RIGHT)
	var key := StringName("corte_%d" % c.uid)
	for i in 4:
		SpellEffects.hit(c, _spec(SpellFactory.Kit.key("Asesino", 0), caster), a)
	eq(a.procs.get(key), 3.0, "límite")
	SpellEffects.hit(c, _spec(SpellFactory.Kit.key("Asesino", 4), caster), b)
	ok(a.procs.has(key), "otra víctima")
	SpellEffects.hit(c, _spec(SpellFactory.Kit.key("Asesino", 2), caster), a)
	ok(c.health >= 490 and not a.procs.has(key), "canje por vida")

func test_counter_guard() -> void:
	var caster := _scene()
	var foe := _dummy(Vector3.FORWARD)
	var c := caster.combatant
	_cast(caster, _spec(SpellFactory.Kit.key("Guerrero", 2), caster))
	_enemy_hit(foe, c, 5)
	ok(c.procs.has(&"replica"), "contraataque disponible")
	eq(c.procs.get(&"furia"), 2.0, "furia defensiva")

func test_assassin_opening() -> void:
	var caster := _scene()
	caster.free_mode = true
	var foe := _dummy(Vector3.FORWARD * 2)
	var casts: Array[SpellSpec] = []
	caster.cast_done.connect(func(s: SpellSpec): casts.append(s))
	var cut := _spec(SpellFactory.Kit.key("Asesino", 0), caster)
	_cast(caster, _spec(SpellFactory.Kit.key("Asesino", 5), caster))
	foe.receive(HitInfo.make(caster.combatant, 1.0, &"fisico", [&"dot"]))
	_cast(caster, cut)
	_cast(caster, cut)
	ok(is_equal_approx(casts[1].damage, casts[2].damage * 1.5), "sigilo potencia solo la apertura y sobrevive al daño periódico")

func test_smoke() -> void:
	var caster := _scene()
	var foe := _dummy(Vector3.FORWARD)
	_cast(caster, _spec(SpellFactory.Kit.key("Ninja", 1), caster))
	_sim(1.2)
	ok(caster.combatant.procs.has(&"velo_ninja") and _dealt(foe) == 0 and caster.combatant.shield == 0, "humo sin daño automático")

func test_combo_ninja() -> void:
	var caster := _scene()
	caster.free_mode = true
	var victim := _dummy(Vector3.FORWARD * 4)
	var mine := SpellArea.cast(caster.combatant, _spec(SpellFactory.Kit.key("Ninja", 4), caster), victim.world_position(), AHEAD)
	mine.step(0.1)
	eq(_dealt(victim), 0.0, "espera")
	_cast(caster, _spec(SpellFactory.Kit.key("Ninja", 2), caster))
	ok(mine.is_queued_for_deletion() and _dealt(victim) > 0, "detonación remota")

func test_combo_mind() -> void:
	var caster := _scene()
	var victim := _dummy(Vector3.FORWARD * 4)
	var well := SpellArea.cast(caster.combatant, _spec(SpellFactory.Kit.key("Mentalista", 4), caster), victim.world_position(), AHEAD)
	well.step(1.0)
	eq(_dealt(victim), 0.0, "primero reúne")
	well.step(1.1)
	ok(_dealt(victim) > 0, "después impacta")

func test_combo_arcane() -> void:
	var caster := _scene()
	caster.free_mode = true
	var casts: Array[SpellSpec] = []
	caster.cast_done.connect(func(s: SpellSpec): casts.append(s))
	for i in [0,1,0]:
		_cast(caster, _spec(SpellFactory.Kit.key("Arcano", i), caster))
	eq(casts[2].count, casts[0].count + 2, "cadena divide orbe")
	eq(casts[1].jumps, _spec(SpellFactory.Kit.key("Arcano", 1), caster).jumps + 2, "orbe amplía cadena")

func test_resonance() -> void:
	var caster := _scene()
	var c := caster.combatant
	GameSession.character.hero_class = "Arcano"
	_group()
	var ray := _spec(SpellFactory.Kit.key("Arcano", 1), caster)
	caster.free_mode = true
	ok(_cast(caster, ray), "sin piezas")
	_sim(0.5)
	ok(not c.procs.has(&"resonancia"), "requiere Prisma")
	c.stats.add_flag(&"test", &"cj_color_4")
	for i in 4:
		caster.cooldowns.clear()
		caster.recovery = 0
		ok(_cast(caster, ray), "lanzamiento")
		_sim(0.5)
		eq(int(c.procs.get(&"resonancia", 0)), (i + 1) % 4, "una carga por lanzamiento")
	await tree.process_frame
	ok(_hits.any(func(h): return h.tags.has(&"reflejo")), "detonación")

func test_class_combat() -> void:
	var caster := _scene()
	var foe := _dummy(Vector3(0, 0, -2))
	var slash := _spec(SpellFactory.Kit.key("Guerrero", 0), caster)
	ok(_cast(caster, slash), "tajo")
	ok(_dealt(foe) > 0.0 and foe.has_status(&"sangrado"), "golpe frontal físico")
	var dart := _spec(SpellFactory.Kit.key("Asesino", 3), caster)
	SpellEffects.hit(caster.combatant, dart, foe)
	ok(foe.has_status(&"envenenado"), "veneno propio")
	var hero := GameSession.character
	hero.hero_class = "Ninja"
	hero.level = 2
	var book := (load("res://scenes/ui/grimorio.tscn") as PackedScene).instantiate()
	book.setup({})
	tree.root.add_child(book)
	var veil := SpellFactory.Kit.key("Ninja", 1)
	book.assign(&"q", veil)
	book.assign(&"q", SpellFactory.Kit.key("Ninja", 2))
	book.assign(&"q", slash.key)
	eq(hero.loadout[&"q"], veil, "bloquea nivel y otra clase")
	book.free()

func test_database_valid() -> void:
	eq(Array(Database.validate()), [], "validate")
	eq(Database.all(&"rune").size(), 14, "14 runas")

func test_all_120_keys() -> void:
	var keys := SpellFactory.all_keys()
	eq(keys.size(), 120, "cantidad")
	for key in keys:
		var p := key.split(".")
		var s := SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2]))
		ok(s.valid and s.key == key and s.name != "", "válido " + key)
		for v: float in [s.damage, s.cost, s.cooldown, s.range, s.radius, s.duration, s.speed, s.tick, s.shield, s.absorb, s.jump_falloff]:
			ok(is_finite(v) and v >= 0.0, "finito " + key)
		ok(s.damage > 0 and s.cost > 0 and s.cooldown > 0, "positivo " + key)

func test_exact_examples() -> void:
	# Proyectil básico sin override de data/spell.
	var bolt := SpellFactory.build(&"hielo", &"proyectil")
	eq(bolt.cost, 12.0, "costo proyectil")
	eq(bolt.damage, 25.0, "daño proyectil")
	var chain := SpellFactory.build(&"hielo", &"area", &"encadenamiento")
	eq(chain.cost, 30.0, "maná")
	eq(chain.duration, 4.0, "duración")
	eq(chain.cooldown, 14.3, "recarga")
	eq(chain.jumps, 3, "saltos")
	eq(chain.jump_falloff, 0.25, "caída")

func test_tiers_and_caster_bonuses() -> void:
	eq([1, 9, 10, 20, 35, 50, 75, 100].map(SpellFactory.tier_for), [0, 0, 1, 2, 3, 4, 5, 6], "tiers")
	var c := actor(Combatant.Faction.PLAYER)
	c.stats.set_base(&"poder_magico", 100.0)
	c.stats.set_base(&"reduccion_costo", 50.0)
	c.stats.set_base(&"saltos_extra", 2.0)
	var s := SpellFactory.build(&"fuego", &"proyectil", &"encadenamiento", c)
	eq(s.damage, 50.0, "poder mágico")
	eq(s.cost, 7.5 * pow(2.0, 0.3), "reducción")
	eq(s.jumps, 5, "saltos extra")

func test_validate_runes() -> void:
	var ch := GameSession.character
	eq(SpellFactory.validate(&"fuego", &"proyectil", &"ninguno", ch), &"falta_runa_fuego", "sin runas")
	GameSession.unlock_rune(&"fuego")
	GameSession.unlock_rune(&"proyectil")
	eq(SpellFactory.validate(&"fuego", &"proyectil", &"ninguno", ch), &"", "con runas")
	eq(SpellFactory.validate(&"agua", &"proyectil", &"ninguno"), &"combinacion_invalida", "inexistente")
	ok(not SpellFactory.build(&"agua", &"rayo").valid, "inválido")

# ---------------- Lanzamiento real (SpellCaster y sus piezas) ----------------

const P := Combatant.Faction.PLAYER
const E := Combatant.Faction.ENEMY
const EYE := Vector3(0, 1, 0)
const AHEAD := Vector3(0, 0, -1)
const DT := 1.0 / 30.0

var _fx: Node3D
var _hits: Array[Dictionary] = []
var _states: Dictionary = {}

func _scene() -> SpellCaster:
	_fx = Node3D.new()
	tree.root.add_child(_fx)
	_nodes.append(_fx)
	SpellVfx.root_override = _fx
	_hits.clear()
	_states.clear()
	var body := Node3D.new()
	var s := StatBlock.new()
	s.set_base(&"vida_max", 1000.0)
	s.set_base(&"mana_max", 1000.0)
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(s, 1, P)
	var caster := SpellCaster.new()
	caster.name = "SpellCaster"
	body.add_child(c)
	body.add_child(caster)
	_fx.add_child(body)
	c.damaged.connect(_record.bind(c))
	return caster

func _record(hit: HitInfo, result: HitResult, target: Combatant) -> void:
	_hits.append({"t": target, "final": result.final, "absorbed": result.absorbed, "tags": hit.tags})

func _dummy(pos: Vector3, life: float = 100000.0) -> Combatant:
	var body := SpellLab.make_dummy(life)
	body.position = pos
	_fx.add_child(body)
	var c := body.get_node(^"Combatant") as Combatant
	c.damaged.connect(_record.bind(c))
	c.status_added.connect(func(id: StringName) -> void: _states[id] = true)
	return c

func _group() -> Array[Combatant]:
	return [_dummy(Vector3(0, 0, -6)), _dummy(Vector3(1.4, 0, -7)), _dummy(Vector3(-1.4, 0, -7)), _dummy(Vector3(3, 0, -8))]

## Avanza la simulación a mano (las pruebas son síncronas).
func _sim(seconds: float) -> void:
	for i in ceili(seconds / DT):
		for n: Node in _fx.find_children("*", "", true, false):
			if n.is_queued_for_deletion():
				continue
			if n is Combatant:
				CombatResolver.tick(n, DT)
			elif n.has_method(&"step"):
				n.call(&"step", DT)

## Nodos de simulación que siguen vivos (no encolados para borrarse).
func _alive(type: Variant) -> int:
	return _fx.find_children("*", "", true, false).filter(
		func(n: Node) -> bool: return is_instance_of(n, type) and not n.is_queued_for_deletion()).size()

func _dealt(to: Combatant = null) -> float:
	var sum := 0.0
	for h in _hits:
		if h.t.faction == E and (to == null or h.t == to):
			sum += h.final
	return sum

func _spec(key: String, c: SpellCaster) -> SpellSpec:
	var p := key.split(".")
	return SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2]), c.combatant)

func _cast(c: SpellCaster, spec: SpellSpec, at: Vector3 = Vector3(0, 0, -6)) -> bool:
	var dir := AHEAD if spec.form != &"area" else (at - EYE).normalized()
	return c.cast(spec, EYE, dir)

func _enemy_hit(from: Combatant, to: Combatant, amount: float) -> HitResult:
	var h := HitInfo.make(from, amount, &"fisico", [&"melee"])
	h.can_crit = false
	h.direction = Vector3(0, 0, 1)
	return to.receive(h)

func test_cast_all_120_in_play() -> void:
	var status := {&"fuego": &"quemado", &"hielo": &"helado", &"electricidad": &"electrizado",
		&"oscuridad": &"maldito", &"arcano": &"marcado", &"gravedad": &"atraido"}
	for key in SpellFactory.all_keys():
		var c := _scene()
		c.free_mode = true
		var foes := _group()
		var s := _spec(key, c)
		var mana := c.combatant.mana
		ok(_cast(c, s), "lanza " + key)
		eq(c.combatant.mana, mana, "libre sin costo " + key)
		if s.form == &"escudo":
			ok(c.combatant.shield > 0.0, "escudo " + key)
			foes[0].body().position = Vector3(0, 0, -1.6)
			ok(_enemy_hit(foes[0], c.combatant, 30.0).absorbed > 0.0, "absorbe " + key)
			_sim(1.2)
			_enemy_hit(foes[0], c.combatant, 5000.0 if s.modifier == &"explosion" else 1.0)
			_sim(s.duration + 0.5)
			eq(c.combatant.shield, 0.0, "escudo termina " + key)
		else:
			_sim(minf(s.duration, 6.0) + 1.5)
		ok(_dealt() > 0.0, "daño " + key)
		ok(_states.has(status[s.element]) or s.form == &"escudo" and s.modifier == &"absorcion", "estado " + key)
		_sim(14.0)
		eq(_alive(SpellProjectile) + _alive(SpellRay) + _alive(SpellArea) + _alive(SpellShield), 0, "libera " + key)
		cleanup()

func test_gdd_example_in_play() -> void:
	var c := _scene()
	_group()
	var s := _spec("hielo.area.encadenamiento", c)
	ok(_cast(c, s), "lanza")
	eq(c.combatant.mana, 970.0, "30 de maná")
	eq(c.cooldown_left(s.key), 14.3, "recarga de área")
	_sim(DT)
	eq(_hits.size(), 4, "objetivo + 3 saltos")
	for i in 3:
		eq(_hits[i + 1].final, _hits[i].final * 0.75, "salto %d pierde 25 %%" % (i + 1))
	_sim(s.duration)
	eq(_alive(SpellArea), 0, "dura 4 s")

func test_absorption_limits() -> void:
	var c := _scene()
	var me := c.combatant
	var s := _spec("arcano.proyectil.absorcion", c)
	s.spent = s.cost
	s.start_absorption(me)
	var echo := MagicUtil.copy_spec(s)
	eq(s.drain_gain("mana", 999.0), s.cost * 0.25, "tope de maná")
	eq(echo.drain_gain("mana", 999.0), 0.0, "eco comparte el límite")
	eq(echo.drain_gain("hp", 999.0), me.max_health() * 0.045, "tope de vida")
	eq(s.drain_gain("hp", 999.0), 0.0, "sin curación repetida")
	var shield := _spec("arcano.escudo.absorcion", c)
	me.mana = 500.0
	_cast(c, shield)
	var before := me.mana
	_enemy_hit(_dummy(Vector3(0, 0, -2)), me, 20.0)
	eq(me.mana - before, 2.4, "retorno del escudo pago")

func test_rotations() -> void:
	var c := _scene()
	var bolt := _spec("hielo.proyectil.ninguno", c)
	var ray := _spec("hielo.rayo.ninguno", c)
	var nova := _spec("fuego.area.explosion", c)
	var ice := _spec("hielo.area.explosion", c)
	eq(bolt.cooldown, 2.0, "rápido")
	eq(ray.cooldown, 5.0, "medio")
	eq(nova.cooldown, 18.0, "explosivo")
	eq(_spec("hielo.area.absorcion", c).cooldown, 18.0, "sostén")
	eq(_spec("hielo.proyectil.persistencia", c).cooldown, 5.2, "charco")
	ok(_cast(c, nova), "nova disponible")
	eq(c.cooldown_left(ice.key), 5.4, "variante elemental")
	c.step(5.5)
	eq(c.can_cast(ice), &"", "segunda variante disponible")
	ok(_cast(c, ice), "rotación")
	eq(c.cooldown_left(nova.key), 12.5, "respeta recarga original")
	eq(c.cooldown_left(bolt.key), 0.0, "proyectil independiente")

func test_cost_and_cooldown() -> void:
	var c := _scene()
	_dummy(Vector3(0, 0, -6))
	var s := _spec("fuego.proyectil.ninguno", c)
	ok(_cast(c, s), "primero")
	eq(c.can_cast(s), &"enfriamiento", "en recarga")
	_sim(s.cooldown + DT)
	c.combatant.mana = 0.0
	eq(c.can_cast(s), &"sin_mana", "sin maná")

func test_double_cast_overcharge_and_milestone_wall() -> void:
	var c := _scene()
	c.combatant.stats.add_flag(&"t", &"lanzamiento_doble")
	var foe := _dummy(Vector3(0, 0, -6))
	var s := _spec("hielo.rayo.ninguno", c)
	_cast(c, s)
	_sim(0.5)
	eq(_hits.size(), 2, "lanzamiento doble")
	c.combatant.stats.remove_source(&"t")
	c.combatant.stats.add_flag(&"t", &"sobrecarga")
	foe.remove_status(&"helado")
	_hits.clear()
	_sim(s.cooldown)
	foe.statuses.clear()
	eq(c.begin_hold(s), &"", "prepara")
	c.update_hold(EYE, AHEAD, 1.2)
	ok(c.release(EYE, AHEAD), "suelta")
	eq(_dealt(), s.damage * 2.0, "con el hito, la carga llega a x2")
	var wall := SpellArea.cast(c.combatant, _spec("fuego.area.persistencia", c), Vector3(0, 0, -6), AHEAD)
	eq(wall.mode, &"wall", "muro ígneo")
	ok(absf(wall.global_basis.x.dot(AHEAD)) < 0.01, "perpendicular a la mira")

func test_channel_follows_and_stops() -> void:
	var c := _scene()
	_dummy(Vector3(0, 0, -6))
	var s := _spec("arcano.rayo.persistencia", c)
	_cast(c, s)
	_sim(1.0)
	ok(_hits.size() >= 4, "golpea cada tick")
	c.stop_channel()
	eq(_alive(SpellRay), 0, "soltar corta")

func test_freeze_shatter_anima_and_gravity() -> void:
	var c := _scene()
	var foe := _dummy(Vector3(0, 0, -6))
	var ice := _spec("hielo.rayo.ninguno", c)
	for i in 3:
		SpellEffects.hit(c.combatant, ice, foe)
	ok(foe.has_status(&"congelado"), "frío acumula y congela")
	_hits.clear()
	SpellEffects.hit(c.combatant, ice, foe)
	eq(_hits[0].final, ice.damage * 1.5, "bono de rotura")
	ok(not foe.has_status(&"congelado"), "rompe el hielo")
	var dark := _spec("oscuridad.rayo.ninguno", c)
	for i in 5:
		var weak := _dummy(Vector3(5 + i, 0, -5), 5.0)
		SpellEffects.hit(c.combatant, dark, weak)
	eq(SummonAlly.of(c.combatant).size(), 3, "máx. 3 ánimas")
	c.combatant.stats.set_base(&"animas_max", 2.0)
	for i in 5:
		SpellEffects.hit(c.combatant, dark, _dummy(Vector3(5 + i, 0, -5), 5.0))
	eq(SummonAlly.of(c.combatant).size(), 5, "talento +2")
	var before := _dealt(foe)
	_sim(6.0)
	ok(_dealt(foe) > before, "las ánimas pelean")
	var enemy := _dummy(Vector3(8, 0, 0))
	var bolt := SpellProjectile.spawn(enemy, _spec("fuego.proyectil.ninguno", c), Vector3(10, 1, 0), Vector3.LEFT)
	SpellArea.singularity(c.combatant, ice, Vector3(6, 1, 3), 6.0, 9.0, 2.0)
	for i in 4:
		bolt.step(DT)
	ok(bolt.velocity.z > 0.5 and bolt.velocity.length() < 28.0, "la gravedad curva y frena")

func test_air_burst_leaves_ground_alone() -> void:
	var c := _scene()
	c.free_mode = true
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80, 1, 80)
	shape.shape = box
	ground.add_child(shape)
	_fx.add_child(ground)
	ground.position.y = -0.5
	await tree.physics_frame
	await tree.physics_frame
	var pool := _spec("fuego.proyectil.persistencia", c)
	var air := SpellProjectile.spawn(c.combatant, pool, EYE, Vector3(0, 1, -1))
	air.life = 0.5
	_sim(1.0)
	eq(_alive(SpellProjectile), 0, "se apagó en el aire")
	eq(_alive(SpellArea), 0, "sin charco debajo")
	SpellProjectile.spawn(c.combatant, pool, EYE, Vector3(0, -1, -1))
	_sim(0.5)
	eq(_alive(SpellArea), 1, "contra el piso sí deja charco")

func test_caps() -> void:
	var c := _scene()
	c.free_mode = true
	var zone := _spec("hielo.area.ninguno", c)
	for i in 12:
		_dummy(Vector3(cos(i) * 2.0, 0, -6 + sin(i) * 2.0))
	_cast(c, zone)
	_sim(DT)
	eq(_hits.size(), zone.max_targets, "tope de objetivos por pulso")
	_sim(0.5)
	eq(_hits.size(), zone.max_targets, "frecuencia limitada")
	for i in 12:
		_cast(c, zone)
	eq(_alive(SpellArea), SpellArea.CAP, "tope de áreas")
	var shot := _spec("hielo.proyectil.ninguno", c)
	for i in SpellProjectile.CAP + 20:
		SpellProjectile.spawn(c.combatant, shot, EYE, Vector3.BACK)
	eq(_alive(SpellProjectile), SpellProjectile.CAP, "tope de proyectiles")

func test_shields() -> void:
	var c := _scene()
	c.free_mode = true
	var me := c.combatant
	var foe := _dummy(Vector3(0, 0, -2))
	var ally := Node3D.new()
	var ally_c := Combatant.new()
	ally_c.name = "Combatant"
	ally_c.setup(StatBlock.new(), 1, P)
	ally.add_child(ally_c)
	_fx.add_child(ally)
	ally.position = Vector3(3, 0, 0)
	_cast(c, _spec("arcano.escudo.encadenamiento", c))
	ok(ally_c.shield > 0.0, "protege aliados")
	_enemy_hit(foe, me, 10.0)
	ok(_dealt(foe) > 0.0, "castiga al atacante")
	me.mana = 100.0
	_cast(c, _spec("arcano.escudo.absorcion", c))
	_enemy_hit(foe, me, 20.0)
	eq(me.mana, 100.0, "escudo gratuito sin devolución")
	var regen := _spec("arcano.escudo.persistencia", c)
	_cast(c, regen)
	_enemy_hit(foe, me, 30.0)
	var low := me.shield
	_sim(3.0)
	ok(me.shield > low, "se regenera")
	_cast(c, _spec("fuego.escudo.explosion", c))
	var broke := [false]
	SpellShield.of(me).broken.connect(func() -> void: broke[0] = true)
	var before := _dealt(foe)
	_enemy_hit(foe, me, 5000.0)
	ok(broke[0] and _dealt(foe) > before, "estalla al romperse")

func test_legendary_hooks() -> void:
	var c := _scene()
	c.free_mode = true
	var me := c.combatant
	var st := me.stats
	var foes := _group()
	var bolt := _spec("electricidad.rayo.ninguno", c)
	st.add_flag(&"t", &"leg_rayo_extra")
	var sizes: Array = []
	for i in 3:
		_hits.clear()
		_cast(c, bolt)
		sizes.append(_hits.size())
	eq(sizes, [1, 1, 2], "cada tercer rayo encadena uno más")
	st.remove_source(&"t")
	st.add_flag(&"t", &"leg_fuego_hielo")
	var fire := _spec("fuego.rayo.ninguno", c)
	_cast(c, _spec("hielo.rayo.ninguno", c))
	_sim(8.0)
	foes[0].statuses.clear()
	_hits.clear()
	_cast(c, fire)
	eq(_hits[0].final, fire.damage * 1.35, "alternar fuego y hielo")
	st.remove_source(&"t")
	st.add_flag(&"t", &"leg_fuego_libre")
	c.free_mode = false
	eq(c.cost_of(fire), fire.cost, "con vida cuesta")
	me.health = 100.0
	eq(c.cost_of(fire), 0.0, "fuego libre con poca vida")
	st.remove_source(&"t")
	c.free_mode = true
	st.add_flag(&"t", &"leg_proyectil_divide")
	_cast(c, _spec("arcano.proyectil.ninguno", c))
	_sim(0.3)
	ok(_alive(SpellProjectile) >= 2, "el proyectil se divide")
	_sim(3.0)
	st.remove_source(&"t")
	st.add_flag(&"t", &"leg_proyectiles_atraen")
	var far := foes[1].body()
	var x := far.position.x
	_cast(c, _spec("fuego.proyectil.ninguno", c))
	_sim(0.4)
	ok(far.position.x < x, "los proyectiles atraen")
	st.remove_source(&"t")
	st.add_flag(&"t", &"leg_senuelo")
	st.add_flag(&"t", &"leg_parpadeo")
	me.dodge_time = 0.3
	_sim(0.1)
	eq(tree.get_nodes_in_group(&"decoys").size(), 1, "señuelo al esquivar")
	eq(me.world_position().z, -5.0, "parpadeo 5 m")
	st.remove_source(&"t")
	st.add_flag(&"t", &"leg_salvar_muerte")
	me.dodge_time = 0.0
	var deaths := [0]
	me.died.connect(func(_h: HitInfo) -> void: deaths[0] += 1)
	_enemy_hit(foes[0], me, 100000.0)
	ok(me.is_alive() and me.health == me.max_health() * 0.3 and deaths[0] == 0, "salva de la muerte")
	_enemy_hit(foes[0], me, 100000.0)
	ok(not me.is_alive(), "una vez cada 90 s")

func test_on_kill_and_mythic_hooks() -> void:
	var c := _scene()
	c.free_mode = true
	var me := c.combatant
	var st := me.stats
	var near := _dummy(Vector3(1, 0, -6))
	st.add_flag(&"t", &"leg_nova_muerte")
	st.add_flag(&"t", &"leg_singularidad")
	SpellEffects.hit(me, _spec("fuego.rayo.ninguno", c), _dummy(Vector3(0, 0, -6), 1.0))
	ok(_dealt(near) > 0.0, "nova al matar")
	eq(tree.get_nodes_in_group(&"gravity_wells").filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).size(), 1, "singularidad")
	st.remove_source(&"t")
	st.add_flag(&"t", &"leg_mit_sobrecarga")
	var s := _spec("hielo.rayo.ninguno", c)
	c.free_mode = false
	_cast(c, s)
	eq(me.health, me.max_health() * 0.95, "mítico: cuesta vida")

func test_form_of_every_element_feels_different() -> void:
	var c := _scene()
	var seen := {}
	for e in SpellFactory.ELEMENTS:
		var p := SpellProjectile.spawn(c.combatant, _spec("%s.proyectil.ninguno" % e, c), EYE, AHEAD)
		seen["%.1f %.1f %.1f %d %.1f" % [p.velocity.length(), p.turn, p.drop, p.pierce, p.attract]] = true
	eq(seen.size(), 6, "cada elemento vuela distinto")

func test_ultimates_run_to_completion() -> void:
	for id: StringName in SpellCaster.ULTIMATES:
		var c := _scene()
		var me := c.combatant
		var foes := _group()
		eq(c.can_ultimate(id), &"bloqueada", "bloqueada " + id)
		me.stats.add_flag(&"t", SpellCaster.ULTIMATES[id])
		eq(c.can_ultimate(id), &"sin_carga", "sin carga " + id)
		SpellEffects.hit(me, _spec("hielo.rayo.ninguno", c), foes[0], 40.0)
		eq(c.ult_charge, 1.0, "se carga con daño " + id)
		c.element_override = &"hielo"
		_hits.clear()
		ok(c.cast_ultimate(EYE, (Vector3(0, 0, -6) - EYE).normalized(), id), "lanza " + id)
		eq(c.ult_charge, 0.0, "gasta carga " + id)
		if id == &"forma_elemental":
			ok(me.stats.has_flag(&"vuelo") and c.form_attack(EYE, AHEAD), "vuelo y ataque")
		_sim(17.0)
		ok(_dealt() > 10.0 * MagicUtil.power(me), "salto de poder " + id)
		ok(_states.has(&"helado"), "estado del elemento " + id)
		eq(_alive(Ultimate) + _alive(DragonAlly) + _alive(SpellProjectile), 0, "termina y libera " + id)
		ok(not me.stats.has_flag(&"vuelo"), "quita el vuelo " + id)
		ok(not c.form_attack(EYE, AHEAD), "atacar después no toca la que se borró " + id)
		cleanup()

func test_dominant_element() -> void:
	var c := _scene()
	GameSession.character.grimoire = {&"arcano.rayo.ninguno": {&"casts": 9}, &"fuego.rayo.ninguno": {&"casts": 2}}
	eq(c.dominant_element(), &"arcano", "el más usado")

func test_spell_lab() -> void:
	var c := _scene()
	var lab := SpellLab.new()
	_fx.add_child(lab)
	eq(lab.dummies.size(), SpellLab.SPOTS.size(), "muñecos")
	var target := lab.dummies[0].get_node(^"Combatant") as Combatant
	SpellEffects.hit(c.combatant, _spec("fuego.rayo.ninguno", c), target)
	ok(lab.dps() > 0.0 and lab.targets_hit() == 1, "mide daño")
	SpellEffects.hit(c.combatant, _spec("fuego.rayo.ninguno", c), target, 100.0)
	_sim(SpellLab.RESPAWN + 0.2)
	ok(target.is_alive(), "reaparece")

func test_holding_charges_damage_and_mana() -> void:
	var c := _scene()
	_dummy(Vector3(0, 0, -6))
	var s := _spec("hielo.rayo.ninguno", c)
	s.cost = 20.0
	var me := c.combatant
	me.mana = me.max_mana()
	c.begin_hold(s)
	c.update_hold(EYE, AHEAD, 0.1)
	eq(c.overcharge_mult(), 1.0, "un toque no carga")
	c.update_hold(EYE, AHEAD, 0.9)
	var before := me.mana
	ok(c.release(EYE, AHEAD), "suelta")
	eq(_dealt(), s.damage * 1.5, "cargado al máximo pega x1.5")
	ok(absf(before - me.mana - 20.0 * Formulas.charge_cost(1.5)) < 0.01, "y cuesta más: %.1f" % (before - me.mana))
	# Sin maná de sobra carga solo hasta lo que puede pagar.
	_sim(s.cooldown + DT)
	_hits.clear()
	me.statuses.clear()
	me.mana = 20.0
	c.begin_hold(s)
	c.update_hold(EYE, AHEAD, 2.0)
	eq(c.overcharge_mult(), 1.0, "no promete daño que no puede pagar")
	ok(c.release(EYE, AHEAD), "sale igual, sin carga")
	ok(me.mana >= 0.0 and me.mana < 0.01, "gasta justo lo que tenía")

func test_basic_attack_gives_mana_back() -> void:
	for kind: StringName in [&"varita", &"baston"]:
		var c := _scene()
		_dummy(Vector3(0, 0, -6))
		var me := c.combatant
		var s := _spec("arcano.proyectil.ninguno", c)
		s.cost = 0.0
		s.refund = Formulas.basic_mana_back(100.0, kind)
		me.mana = 0.0
		ok(c.cast(s, EYE, AHEAD, 2.0), "%s: sin maná se dispara igual" % kind)
		_sim(0.5)
		eq(me.mana, me.max_mana() * float(Formulas.BASIC_MANA[kind]) / 100.0, "%s: al acertar vuelve maná" % kind)

func test_flight_reuse() -> void:
	var c := _scene()
	var s := _spec("arcano.proyectil.ninguno",c)
	var shot := SpellProjectile.spawn(c.combatant,s,EYE,AHEAD)
	var vis := shot.get_child(0) as VfxNode
	vis.advance(0.03)
	var generation := vis.flight_id
	shot.hit_uids.append(123)
	shot.split = 3
	shot._finish()
	ok(not shot.is_inside_tree(),"desactivar fuera del mundo")
	var next := SpellProjectile.spawn(c.combatant,s,EYE,Vector3.BACK)
	ok(next == shot and next.get_child(0) == vis,"reciclar cuerpo y efecto")
	ok(vis.flight_id != generation and vis.age == 0.0,"estela independiente")
	ok(next.hit_uids.is_empty() and next.split == 0 and not next._done,"limpiar modificadores")
	next._finish()

extends Node
## Maneja al jugador con PlayerCommand sobre la arena, en tiempo de física. Lo lanza tests/unit/test_player.gd.

const E := Combatant.Faction.ENEMY

var arena: Node3D
var player: Player
var dummy: Node3D
var cmd := PlayerCommand.new()
var failures := 0
var checks := 0
var hits: Array[float] = []

func _ready() -> void:
	SettingsService.path = "user://test/settings.cfg"
	SaveService.dir = "user://test/saves"
	SaveService.autosave_enabled = false
	_run.call_deferred()

func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("SIM FALLA: ", msg)

func _run() -> void:
	var only := OS.get_cmdline_user_args()
	for m: Dictionary in get_script().get_script_method_list():
		var name: String = m.name
		if name.begins_with("case_") and (only.is_empty() or only[0] in name):
			await _fresh()
			await call(name)
	print("SIM %s: %d comprobaciones, %d fallas" % ["OK" if failures == 0 and checks > 0 else "FALLA", checks, failures])
	get_tree().quit(1 if failures or checks == 0 else 0)

func _fresh() -> void:
	if arena:
		arena.queue_free()
		await get_tree().process_frame
	GameSession.new_game(0, "Sim", &"normal")
	CombatResolver.rng.seed = 1
	Engine.time_scale = 1.0
	arena = (load("res://tests/escenas/arena.tscn") as PackedScene).instantiate()
	arena.arma = &""
	add_child(arena)
	player = arena.player
	player.get_node(^"PlayerInput").set_physics_process(false)
	dummy = arena.dummies[0]
	cmd = PlayerCommand.new()
	hits.clear()
	dummy.combatant.damaged.connect(func(_h: HitInfo, r: HitResult) -> void: hits.append(r.final))
	await step(0.3)

func step(seconds: float) -> void:
	for i in maxi(1, roundi(seconds * 60.0)):
		await get_tree().physics_frame
		cmd.tick += 1
		player.apply_command(cmd, 1.0 / 60.0)

func press(bits: int, seconds: float = 0.02) -> void:
	cmd.buttons |= bits
	await step(seconds)
	cmd.buttons &= ~bits
	await step(1.0 / 60.0)

func equip(slot: StringName, id: StringName) -> void:
	var item := ItemInstance.new()
	item.uid = "sim_" + id
	item.base_id = id
	GameSession.character.equipment[slot] = item
	EventBus.equipment_changed.emit(slot)
	player.combatant.stats.add_mod(&"sim", &"critico_prob", -1000.0)
	await step(0.5)

func place(at: Vector3) -> void:
	player.global_position = at
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	await step(0.2)

func flat_speed() -> float:
	return Vector2(player.velocity.x, player.velocity.z).length()

# --- Movimiento ---

func case_class_dash() -> void:
	GameSession.character.level = 40
	player.caster.free_mode = true
	for entry in [["Asesino", 5, 5.0, 1.5], ["Asesino", 15, -4.0, 0.8], ["Ninja", 6, 3.5, 4.0], ["Ninja", 16, 0.0, 4.0]]:
		GameSession.character.hero_class = entry[0]
		player.combatant.hero_class = entry[0]
		await place(Vector3(5, 0.05, 12))
		var key := SpellFactory.Kit.key(entry[0], entry[1]).split(".")
		var s := SpellFactory.build(key[0], key[1], key[2], player.combatant)
		var at := player.global_position
		ok(player.caster.cast(s, player.eye_position(), Vector3.FORWARD), "activar " + s.name)
		ok(is_equal_approx(player.combatant.procs.get(&"velo_ninja", 0.0) - player.combatant.clock, entry[3]), "sigilo " + s.name)
		await step(0.4)
		var travel := player.global_position - at
		ok(absf(travel.z + entry[2]) < 0.15 and absf(travel.x - s.dash.x) < 0.15, "%s recorrido %s" % [s.name, travel])

func case_dash_collision() -> void:
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4, 4, 0.1)
	collider.shape = box
	wall.add_child(collider)
	arena.add_child(wall)
	wall.global_position = Vector3(5, 1, 10)
	await place(Vector3(5, 0.05, 12))
	player.combatant.hero_class = "Asesino"
	player.start_dash(Vector2(0, 5))
	await step(0.35)
	ok(player.global_position.z > 10 and player.global_position.z < 11, "la pared detiene el avance")

func case_speed() -> void:
	await place(Vector3(5, 0.05, 12))
	cmd.move = Vector2(0, 1)
	await step(0.5)
	ok(absf(flat_speed() - Player.WALK) < 0.1, "caminar: %.2f" % flat_speed())
	cmd.buttons = PlayerCommand.SPRINT
	await step(0.5)
	ok(absf(flat_speed() - Player.SPRINT) < 0.15, "correr: %.2f" % flat_speed())
	cmd.move = Vector2.ZERO
	cmd.buttons = 0
	await step(0.25)
	ok(flat_speed() < 0.05, "frena rápido: %.2f" % flat_speed())

func case_jump() -> void:
	await place(Vector3(5, 0.05, 12))
	var y := player.global_position.y
	var top := y
	cmd.buttons = PlayerCommand.JUMP
	for i in 30:
		await step(1.0 / 60.0)
		top = maxf(top, player.global_position.y)
	cmd.buttons = 0
	ok(top - y > 0.9 and top - y < 1.6, "altura de salto: %.2f" % (top - y))
	await step(0.6)
	ok(player.is_on_floor(), "vuelve al piso")
	var h := top - y
	await press(PlayerCommand.JUMP)
	await step(0.15)
	var before := player.velocity.y
	await press(PlayerCommand.JUMP)
	ok(player.velocity.y < before, "sin hito no hay doble salto (%.2f)" % h)
	GameSession.character.level = 15
	GameSession.rebuild_stats()
	await step(1.0)
	await press(PlayerCommand.JUMP)
	await step(0.25)
	await press(PlayerCommand.JUMP)
	ok(player.velocity.y > 5.0, "doble salto: %.2f" % player.velocity.y)

func case_step_up() -> void:
	await place(Vector3(-8, 0.05, 2.0))
	cmd.move = Vector2(0, 1)
	await step(1.4)
	ok(player.global_position.y > 0.6, "sube escalones: y=%.2f" % player.global_position.y)
	await place(Vector3(-13, 0.05, 3.0))
	await step(1.0)
	ok(player.global_position.y < 0.2 and player.global_position.z > 1.0, "no sube 0.8 m: %s" % player.global_position)

func case_dodge() -> void:
	await place(Vector3(5, 0.05, 12))
	var start := player.global_position
	cmd.move = Vector2(1, 0)
	await press(PlayerCommand.DODGE)
	cmd.move = Vector2.ZERO
	ok(absf(player.combatant.stamina - 80.0) < 0.1, "esquiva cuesta 20: %.1f" % player.combatant.stamina)
	var r := player.combatant.receive(_attack(10.0))
	ok(r.dodged and r.final == 0.0, "invulnerable al esquivar")
	await step(0.4)
	ok(player.global_position.x - start.x > 2.0, "desplazamiento de esquiva: %.2f" % (player.global_position.x - start.x))
	ok(not player.combatant.receive(_attack(10.0)).dodged, "las i-frames terminan")
	player.combatant.stats.add_mod(&"sim", &"costo_esquiva_pct", -50.0)
	player.combatant.stamina = 100.0
	await press(PlayerCommand.DODGE)
	ok(absf(player.combatant.stamina - 90.0) < 0.1, "costo modificado por stats: %.1f" % player.combatant.stamina)

# --- Combate ---

func _attack(amount: float) -> HitInfo:
	var h := HitInfo.make(dummy.combatant, amount, &"fisico", [&"melee"])
	h.can_crit = false
	h.direction = (player.global_position - dummy.global_position).normalized()
	return h

func case_combo() -> void:
	await equip(&"arma_principal", &"espada_hierro")
	await place(Vector3(0, 0.05, -0.6))
	var base: float = player.combatant.stats.get_stat(&"dano_arma")
	player.combatant.stats.add_mod(&"sim_combo", &"mana_regen", -player.combatant.stats.get_stat(&"mana_regen"))
	player.combatant.mana = 0.0
	await press(PlayerCommand.ATTACK)
	await step(0.2)
	await press(PlayerCommand.ATTACK)
	await step(0.4)
	await press(PlayerCommand.ATTACK)
	await step(1.2)
	player.combatant.stats.remove_source(&"sim_combo")
	ok(absf(player.combatant.mana - 15.0) < 0.1, "cada tajo que acierta devuelve 5 %% del maná: %.1f" % player.combatant.mana)
	ok(hits.size() == 3, "3 golpes de combo, fueron %d %s" % [hits.size(), hits])
	if hits.size() == 3:
		ok(hits[0] > base * 0.8 and absf(hits[2] / hits[0] - 1.35) < 0.01, "daño del combo %s (arma %.1f)" % [hits, base])
	ok(player.combatant.stamina < 100.0, "gasta resistencia")
	hits.clear()
	cmd.buttons = PlayerCommand.ATTACK
	await step(1.2)
	cmd.buttons = 0
	await step(0.8)
	ok(hits.size() == 1 and hits[0] > base * 1.8, "ataque pesado al mantener: %s" % [hits])

func case_block() -> void:
	await equip(&"arma_principal", &"espada_hierro")
	await equip(&"arma_secundaria", &"escudo_madera")
	await place(Vector3(0, 0.05, 0.0))
	cmd.buttons = PlayerCommand.SECONDARY
	await step(0.05)
	var r := player.combatant.receive(_attack(20.0))
	ok(r.parried and r.final == 0.0, "parada perfecta al levantar")
	ok(dummy.combatant.has_status(&"aturdido"), "la parada aturde")
	await step(0.5)
	var hp := player.combatant.health
	var st := player.combatant.stamina
	r = player.combatant.receive(_attack(20.0))
	ok(r.blocked and r.final < 14.0 and hp - player.combatant.health < 14.0, "bloqueo reduce: %.1f" % r.final)
	ok(player.combatant.stamina < st, "bloquear gasta resistencia")
	var back := _attack(20.0)
	back.direction = -back.direction
	ok(not player.combatant.receive(back).blocked, "por la espalda no bloquea")
	cmd.buttons = 0
	await step(0.1)
	ok(not player.combatant.blocking, "suelta el escudo")

func case_bow() -> void:
	await equip(&"arma_principal", &"arco_caza")
	await place(Vector3(0, 0.05, 8.0))
	cmd.pitch = -0.02
	cmd.buttons = PlayerCommand.ATTACK
	await step(0.9)
	cmd.buttons = 0
	await step(0.8)
	ok(hits.size() == 1 and hits[0] > 0.0, "la flecha pega a 10 m: %s" % [hits])

func case_staff() -> void:
	await equip(&"arma_principal", &"baston_aprendiz")
	await place(Vector3(0, 0.05, 4.0))
	cmd.pitch = -0.08
	var mana := player.combatant.mana
	await press(PlayerCommand.ATTACK)
	ok(player.combatant.mana == mana, "el proyectil sale tras la anticipación")
	await step(0.1)
	ok(is_equal_approx(player.combatant.mana, player.combatant.max_mana()), "el ataque básico no gasta maná")
	await step(0.8)
	ok(hits.size() >= 1 and hits[0] >= 25.0, "daño base 25 (+poder): %s" % [hits])
	hits.clear()
	player.combatant.stats.add_mod(&"sim", &"mana_regen", -player.combatant.stats.get_stat(&"mana_regen"))
	player.combatant.mana = 0.0
	await press(PlayerCommand.ATTACK)
	await step(1.0)
	ok(absf(player.combatant.mana - 6.0) < 0.1, "sin maná el básico sale igual y al pegar devuelve 6: %.1f" % player.combatant.mana)
	ok(hits.size() == 1 and hits[0] >= 25.0, "y pega entero: %s" % [hits])
	hits.clear()
	player.combatant.mana = player.combatant.max_mana()
	mana = player.combatant.mana
	cmd.buttons = PlayerCommand.ATTACK
	await step(1.3)
	ok(hits.is_empty(), "mantener carga, no dispara")
	cmd.buttons = 0
	await step(0.1)
	ok(absf(mana - player.combatant.mana) < 0.1, "cargado tampoco gasta: %.2f" % (mana - player.combatant.mana))
	await step(0.8)
	ok(hits.size() >= 1 and hits[0] >= 25.0 * 2.4, "y pega más: %s" % [hits])
	ok(player.combatant.mana >= mana - 0.1, "ni al acertar: %.2f" % (mana - player.combatant.mana))

func case_respawn() -> void:
	GameSession.world.expedition[&"active"] = true
	GameSession.add_resource(&"oro", 100)
	player.respawn_point = Transform3D(Basis.IDENTITY, Vector3(6, 0.05, 10))
	var events := [0, 0]
	var died := func() -> void: events[0] += 1
	var back := func() -> void: events[1] += 1
	EventBus.player_died.connect(died)
	EventBus.player_respawned.connect(back)
	var kill := _attack(100000.0)
	kill.blockable = false
	player.combatant.receive(kill)
	await step(0.1)
	ok(player.dead and events[0] == 1, "muere una vez")
	ok(GameSession.resource(&"oro") == 50, "penalidad 50 %% de lo no asegurado: %d" % GameSession.resource(&"oro"))
	await step(Player.RESPAWN_DELAY + 0.3)
	if player.dead:
		player.respawn()
	await step(0.1)
	ok(not player.dead and events[1] == 1, "reaparece")
	ok(player.global_position.distance_to(Vector3(6, 0, 10)) < 0.3, "en el santuario: %s" % player.global_position)
	ok(player.health_ratio() == 1.0, "con la vida llena")
	EventBus.player_died.disconnect(died)
	EventBus.player_respawned.disconnect(back)

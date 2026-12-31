extends Node
## El invitado acompaña al anfitrión: lo sigue cuando entra o sale de una mazmorra y recibe golpes, experiencia y botín de su mundo.

var net
var coop
var _foe := Combatant.new() ## quien pega, para que valgan las defensas contra enemigos
var _beside := false ## estaba con el anfitrión en el último aviso
var _where := ""
var _wait := 0.0
var _going := false
var _pull := false ## hay que ir con él apenas se pueda (muerto o cargando no se puede)

func bind(party: Node, owner_: Node) -> void:
	net = party
	coop = owner_
	_foe.stats = StatBlock.new()
	_foe.stats.set_base(&"vida_max", 1000000.0)
	_foe.faction = Combatant.Faction.ENEMY
	net.hurt.connect(_hurt)
	net.rewarded.connect(_reward)
	net.shown.connect(_show)
	EventBus.peer_hit.connect(_peer_hit)

func _exit_tree() -> void:
	_foe.free()


# --- Anfitrión ---

func _peer_hit(id: int, h: HitInfo) -> void:
	var src := h.source
	if net.local_id == 1 and (src == null or src.faction == Combatant.Faction.ENEMY): # sin dueño: trampas y disparos de quien ya murió
		net.send_hurt(id, [h.amount, String(h.element), h.direction, h.knockback, h.stagger, h.blockable, h.dodgeable, src.level if src else GameSession.character.level, h.statuses])

## La llama World después de sortear el botín: el invitado recibe el mismo, y cada uno junta su copia.
func share_kill(info: Dictionary, loot: Dictionary) -> void:
	if net.local_id == 1 and not net.viewers.is_empty():
		var items: Array = loot.get("items", []).map(func(it: ItemInstance) -> Dictionary: return it.to_dict())
		net.send_kill(coop.zone, {"id": String(info.id), "level": int(info.level), "elite": bool(info.elite), "pos": info.pos, "uid": String(info.uid),
			"loot": {"items": items, "resources": loot.get("resources", {})}})

## El botín que mandó el anfitrión, con identificadores propios para que las dos copias no se confundan al intercambiar.
func _loot(data: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var items: Array[ItemInstance] = []
	for row: Variant in data.get("items", []):
		if row is Dictionary and Database.get_def(&"item", StringName(str(row.get("base_id", "")))):
			var it := ItemInstance.from_dict(row)
			it.uid = LootService.new_uid(rng)
			items.append(it)
	return {"items": items, "resources": data.get("resources", {})}

func _process(delta: float) -> void:
	_wait -= delta
	if not net.local_id:
		if not coop.link.busy: # otra sala empieza de cero
			_beside = false
			_pull = false
			_where = ""
		return
	if _wait > 0.0:
		return
	_wait = 0.5
	if net.local_id == 1:
		if not SceneRouter.busy and is_instance_valid(GameSession.player):
			net.tell(_tale())
	else:
		_follow()

func _tale() -> Dictionary:
	var out := {"mision": "", "paso": "", "zona": String(GameSession.world.region), "viaje": {}}
	for q: StringName in QuestService.active_quests():
		var def := Database.get_def(&"quest", q) as QuestDefinition
		var step := QuestService.current_step(q)
		if def and step:
			out.mision = def.display_name
			out.paso = step.text + (" %d/%d" % [QuestService.progress(q), step.count] if step.count > 1 else "")
			break
	if Expedition.active():
		var e := GameSession.world.expedition
		out.viaje = {"seed": int(e.get(&"seed", 0)), "stratum_id": String(e.get(&"stratum_id", "")), "stratum": int(e.get(&"stratum", 0)),
			"template": String(e.get(&"template", "")), "depth": int(e.get(&"depth", 1)), "modifiers": (e.get(&"modifiers", []) as Array).map(func(m: Variant) -> String: return String(m))}
	return out


# --- Invitado ---

func helping() -> bool:
	return GameSession.world != null and Expedition.active() and bool(GameSession.world.expedition.get(&"coop", false))

func _follow() -> void:
	if _going or SceneRouter.busy or net.tale.is_empty() or not net.poses.has(1) or net.poses[1][1] == "":
		return
	var place: String = net.poses[1][1]
	if place != _where:
		var together := _beside
		_where = place
		_beside = false
		if together and place != coop.zone and (place.begins_with("exp") or coop.zone.begins_with("exp")):
			EventBus.toast.emit("Vas con %s" % net.members[1].name, &"info")
			_pull = true
	if _pull:
		_pull = place != coop.zone
		if _pull:
			go()
		return
	_beside = place == coop.zone and net.poses.has(net.local_id) and net.poses[net.local_id][2].distance_to(net.poses[1][2]) <= net.REACH

## Aparece al lado del anfitrión, esté donde esté. Devuelve por qué no se puede, o "".
func go() -> String:
	var p := GameSession.player as Player
	if _going or SceneRouter.busy or not is_instance_valid(p) or p.dead or not net.poses.has(1) or net.poses[1][1] == "":
		return "Todavía no se puede. Probá en un momento."
	if Expedition.active() and not helping():
		return "Primero salí de tu expedición."
	_going = true
	var trip: Dictionary = net.tale.get("viaje", {}) if net.tale.get("viaje") is Dictionary else {}
	if net.poses[1][1] != coop.zone:
		if String(net.poses[1][1]).begins_with("exp"):
			await _enter(trip)
		else:
			var back := StringName(net.tale.get("zona", "valle"))
			if Database.get_def(&"region", back) != null:
				_finish()
				GameSession.world.position = net.poses[1][2]
				await SceneRouter.goto_region(back, &"guardado")
	_going = false
	if not net.poses.has(1) or net.poses[1][1] != coop._place() or not is_instance_valid(World.current):
		return ""
	var at: Vector3 = net.poses[1][2]
	p = GameSession.player as Player
	if is_instance_valid(p) and not p.dead:
		if World.current.continent and not is_instance_valid(World.current.continent.under(at)):
			GameSession.world.position = at
			await SceneRouter.goto_region(Continent.at(at), &"guardado")
		else:
			p.place(Transform3D(p.global_basis, World.current.beside(at)))
	return ""

func _enter(trip: Dictionary) -> void:
	if not trip.get("seed") is int or not trip.get("modifiers") is Array or trip.modifiers.size() > 12:
		return
	var w := GameSession.world
	var here := (GameSession.player as Player).global_position
	if not helping():
		SaveService.autosave()
	var back: Array = w.expedition.get(&"back", []) if helping() else [String(w.region), here.x, here.y, here.z]
	w.expedition = {&"active": true, &"coop": true, &"back": back, &"seed": trip.seed, &"stratum_id": StringName(trip.get("stratum_id", "")),
		&"stratum": int(trip.get("stratum", 0)), &"template": StringName(trip.get("template", "")), &"depth": clampi(int(trip.get("depth", 1)), 1, 999),
		&"modifiers": trip.modifiers.map(func(m: Variant) -> StringName: return StringName(str(m))), &"tier": 0, &"started": int(GameSession.character.stats_log.get(&"tiempo", 0))}
	await SceneRouter.goto_dungeon(w.expedition.duplicate(true))

## Termina la visita a la mazmorra ajena: lo juntado queda a salvo.
func _finish() -> Array:
	if not helping():
		return []
	var back: Array = GameSession.world.expedition.get(&"back", [])
	GameSession.world.expedition = {&"active": false}
	GameSession.secure_resources()
	return back

## Al cargar una partida guardada adentro.
func drop() -> void:
	var back := _finish()
	if back.size() == 4:
		GameSession.world.region = StringName(back[0])
		GameSession.world.position = Vector3(back[1], back[2], back[3])

## Deja la mazmorra del otro y vuelve a donde estaba: porque se acabó la sala o porque quiere.
func home(why := "La sala se cerró. Volvés a tu mundo.") -> void:
	_beside = false
	_pull = false
	_where = ""
	if _going or not helping() or SceneRouter.busy:
		return
	_going = true
	drop()
	EventBus.toast.emit(why, &"info")
	await SceneRouter.goto_region(GameSession.world.region, &"guardado")
	_going = false

func _hurt(d: Array) -> void:
	var c := GameSession.player_combatant()
	if not c or c.dead or not coop.shared.expires:
		return
	if not (d[0] is float and d[1] is String and d[2] is Vector3 and d[3] is float and d[4] is float and d[5] is bool and d[6] is bool and d[7] is int and d[8] is Array):
		return
	if not is_finite(d[0]) or d[0] < 0.0 or not d[2].is_finite() or not is_finite(d[3]) or d[8].size() > 6:
		return
	_foe.refill() # nada de un golpe queda para el siguiente
	_foe.procs.clear()
	_foe.level = clampi(d[7], 1, 200)
	var h := HitInfo.make(_foe, minf(d[0], c.max_health() * 4.0), StringName(d[1]), [&"melee"])
	h.direction = d[2]
	h.position = c.aim_point()
	h.knockback = clampf(d[3], -24.0, 20.0)
	h.stagger = clampf(d[4], 0.0, 200.0)
	h.blockable = d[5]
	h.dodgeable = d[6]
	for s: Variant in d[8]:
		if s is Dictionary and Database.get_def(&"status", StringName(str(s.get("id", "")))) and is_finite(float(s.get("seconds", 0.0))) and is_finite(float(s.get("potency", 0.0))):
			h.statuses.append({"id": StringName(str(s.id)), "seconds": clampf(float(s.get("seconds", 0.0)), 0.0, 20.0), "potency": float(s.get("potency", 0.0))})
	c.receive(h)

## La misma cuenta que una muerte propia: experiencia, misiones y botín salen de escuchar esto.
func _reward(k: Dictionary) -> void:
	var d := Database.get_def(&"enemy", StringName(str(k.get("id", "")))) as EnemyDefinition
	if not d or not k.get("level") is int or not k.get("pos") is Vector3 or not k.pos.is_finite() or not is_instance_valid(World.current) or SceneRouter.busy:
		return
	var level := clampi(k.level, 1, GameSession.character.level + 5) # acompañar a alguien muy fuerte no sube veinte niveles de golpe
	var info := {"id": d.id, "level": level, "elite": k.get("elite") == true, "boss": d.boss, "pos": k.pos, "killer_class": GameSession.character.hero_class,
		"uid": StringName(str(k.get("uid", ""))), "named": d.tags.has(&"con_nombre"), "archetype": d.archetype, "tags": d.tags}
	if k.get("loot") is Dictionary:
		info["loot"] = _loot(k.loot)
	EventBus.enemy_killed.emit(info)

func _show(kind: String, d: Array) -> void:
	if not is_instance_valid(World.current) or not coop.shared.expires:
		return
	match kind:
		"marca":
			if d.size() == 7 and d[0] is String and d[1] is Vector3 and d[2] is Vector3 and d[3] is float and d[4] is float and d[5] is Color and d[6] is float and d[1].is_finite() and d[3] < 100.0:
				Telegraph.spawn(World.current, StringName(d[0]), d[1], d[2], d[3], d[4], d[5], clampf(d[6], 0.05, 20.0), true)
		"disparo":
			if d.size() == 4 and d[0] is Vector3 and d[1] is Vector3 and d[2] is String and d[3] is bool and d[0].is_finite() and d[1].is_finite() and d[1].length() > 0.1:
				EnemyProjectile.fire(World.current, null, d[0], d[1], minf(d[1].length(), 100.0), 0.0, StringName(d[2]), {"ghost": true, "arrow": d[3]})
		"anillo":
			if d.size() == 3 and d[0] is Vector3 and d[1] is float and d[2] is float and d[0].is_finite():
				PantanoAttacks.ring(World.current, d[0], clampf(d[1], 0.0, 40.0), clampf(d[2], 0.1, 40.0))
		"rayo":
			if d.size() == 4 and d[0] is Vector3 and d[1] is Vector3 and d[2] is String and d[3] is float and d[0].is_finite() and d[1].is_finite():
				EnemyAttacks.beam_visual(World.current, d[0], d[1], StringName(d[2]), clampf(d[3], 0.01, 3.0))

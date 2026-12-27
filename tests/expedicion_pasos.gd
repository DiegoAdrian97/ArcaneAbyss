extends "res://tests/partida_bot_pasos.gd"
## Expediciones con todos los modificadores a la vez, peleando con todo: cada hechizo, las cuatro definitivas y un conjunto
## distinto por sala. Busca usos de cosas ya borradas (en la versión instalada eso cierra el juego), así que va con depurador:
##   yes c | godot --headless --path . -d --fixed-fps 60 -s res://tests/manos.gd -- expedicion [estrato…]

const SECONDS := 7.0

func _spells() -> Array[SpellSpec]:
	var out: Array[SpellSpec] = []
	for e: StringName in SpellFactory.ELEMENTS:
		for f: StringName in SpellFactory.FORMS:
			for m: StringName in SpellFactory.MODIFIERS:
				var s := SpellFactory.build(e, f, m, player.combatant)
				if s.invalid_reason == &"":
					out.append(s)
	out.shuffle()
	return out

func _dress(col: CollectionDefinition) -> void:
	for p: StringName in col.pieces:
		var it := LootService.make_item(p, 60, &"conjunto")
		var slot := it.definition().slot
		GameSession.character.equipment[&"anillo_1" if slot == &"anillo" else slot] = it
	GameSession.rebuild_stats()
	for f: StringName in SpellCaster.ULTIMATES.values():
		GameSession.stats.add_flag(&"prueba", f)

func _run() -> void:
	seed(7)
	GameSession.new_game(SLOT, "Expedición", &"normal")
	GameSession.character.level = 60
	await SceneRouter.start_game(SLOT)
	await loaded()
	var mods := Database.all(&"modifier").map(func(m: ExpeditionModifierDefinition) -> StringName: return m.id)
	var sets := Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return c.gear)
	var strata := Array(OS.get_cmdline_user_args()).filter(func(a: String) -> bool: return a.begins_with("estrato"))
	var turn := 0
	for id: String in strata if not strata.is_empty() else ["estrato_1", "estrato_2", "estrato_3", "estrato_4", "estrato_5"]:
		var opts := Expedition.start(StringName(id), 5, mods, 11 + turn)
		await SceneRouter.goto_dungeon(opts)
		await loaded()
		buff()
		check(dungeon.mods != null, "%s: con los %d modificadores" % [id, mods.size()])
		var caster := player.caster
		caster.free_mode = true
		for room: int in dungeon.encounters:
			_dress(sets[turn % sets.size()])
			turn += 1
			player.combatant.refill()
			await teleport(room_center(room) + Vector3.UP * 0.3)
			var spells := _spells()
			var ults := SpellCaster.ULTIMATES.keys()
			for i in int(SECONDS * 60.0):
				if not is_instance_valid(player) or dungeon == null:
					break
				player.combatant.refill()
				var foes := MagicUtil.hostiles(Combatant.Faction.PLAYER, player.global_position, 25.0)
				if not foes.is_empty():
					face(foes[0].aim_point())
				var eye := player.global_position + Vector3.UP * 1.6
				var dir := (foes[0].aim_point() - eye).normalized() if not foes.is_empty() else -player.global_basis.z
				if i % 6 == 0:
					caster.cast(spells[(i / 6) % spells.size()], eye, dir)
				if i % 90 == 30:
					caster.cast_ultimate(eye, dir, ults[(i / 90 + turn) % ults.size()])
				if i % 150 == 140 and is_instance_valid(caster.ultimate):
					caster.ultimate.finish()
				cmd.buttons = PlayerCommand.ATTACK if i % 20 < 10 else 0
				await frames(1)
			cmd.buttons = 0
			print("sala %d de %s, quedan %d enemigos" % [room, id, get_tree().get_nodes_in_group(&"enemies").size()])
		Expedition.extract()
		check(true, "%s recorrido" % id)
	print("EXPEDICION: %d bien, %d fallas" % [passes, fails.size()])
	get_tree().quit(1 if fails else 0)

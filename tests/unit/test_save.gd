extends "res://tests/test_case.gd"

func _fill() -> void:
	GameSession.new_game(1, "Ana", &"dificil")
	var c := GameSession.character
	GameSession.grant_xp(5000)
	GameSession.add_resource(&"oro", 77)
	GameSession.unlock_rune(&"hielo")
	GameSession.discover_spell(&"hielo.area.encadenamiento")
	var rng := LootService.seeded(2)
	var it := LootService.make_item(&"espada_hierro", 4, &"raro", rng)
	InventoryService.add(it)
	InventoryService.equip(it.uid)
	InventoryService.add(LootService.make_item(&"anillo_cobre", 2, &"legendario", rng))
	c.stash.append(LootService.make_item(&"tunica_gastada", 1, &"magico", rng))
	c.loadout[&"q"] = &"hielo.area.encadenamiento"
	c.decisions[&"s1"] = &"anillo"
	c.quests[&"m1"] = {&"state": &"activa", &"step": 2, &"progress": 1}
	GameSession.world.position = Vector3(1.5, 2.0, -3.25)
	GameSession.world.flags[&"puente"] = true
	GameSession.world.opened[&"cofre_1"] = true
	GameSession.world.expedition[&"modifiers"] = [&"niebla"]

func _state() -> String:
	return JSON.stringify([GameSession.character.to_dict(), GameSession.world.to_dict()], "", true, true)

func _clean() -> void:
	SaveService.delete(1)

func test_round_trip() -> void:
	_clean()
	_fill()
	var before := _state()
	eq(SaveService.save(1), OK, "guardar")
	GameSession.new_game(0, "otra")
	eq(SaveService.load(1), OK, "cargar")
	eq(_state(), before, "igualdad")
	ok(GameSession.character.equipment[&"arma_principal"] is ItemInstance, "equipo")
	ok(GameSession.character.runes.has(&"hielo"), "runas StringName")
	eq(GameSession.world.position, Vector3(1.5, 2.0, -3.25), "posición")
	eq(GameSession.difficulty, &"dificil", "dificultad")
	eq(SaveService.list_slots()[0]["name"], "Ana", "lista")
	_clean()

func _corrupt(file: String, text: String) -> void:
	var f := FileAccess.open(file, FileAccess.WRITE)
	f.store_string(text)

func test_corrupted_main_uses_bak() -> void:
	_clean()
	_fill()
	SaveService.save(1)
	GameSession.add_resource(&"oro", 1)
	SaveService.save(1)
	_corrupt(SaveService.path(1), "{basura")
	eq(SaveService.load(1), OK, "carga bak")
	eq(GameSession.resource(&"oro"), 77, "versión anterior")
	SaveService.save(1)
	_corrupt(SaveService.path(1), "")
	eq(SaveService.load(1), OK, "el bak sano no se pisó con el roto")
	_corrupt(SaveService.path(1) + ".bak", "x")
	eq(SaveService.load(1), ERR_FILE_CORRUPT, "todo roto")
	_clean()
	eq(SaveService.load(1), ERR_FILE_NOT_FOUND, "vacío")

func test_interrupted_write() -> void:
	_clean()
	_fill()
	SaveService.save(1)
	# Corte a mitad de la escritura: queda un .tmp a medias.
	_corrupt(SaveService.path(1) + ".tmp", "{\"schema\": 1, \"char")
	eq(SaveService.load(1), OK, "principal intacto")
	eq(GameSession.resource(&"oro"), 77, "datos")
	# Corte entre principal→bak y tmp→principal.
	DirAccess.rename_absolute(SaveService.path(1), SaveService.path(1) + ".bak")
	eq(SaveService.load(1), OK, "respaldo")
	DirAccess.rename_absolute(SaveService.path(1) + ".bak", SaveService.path(1) + ".tmp")
	eq(SaveService.load(1), OK, "temporal completo como último recurso")
	_clean()

func test_migration_and_tolerance() -> void:
	_clean()
	DirAccess.make_dir_recursive_absolute(SaveService.dir)
	_corrupt(SaveService.path(1), JSON.stringify({"schema": 0, "character": {"nombre_viejo": "Beto"}, "world": {}}))
	SaveService.migrations[0] = func(d: Dictionary) -> Dictionary:
		d.character["name"] = d.character.nombre_viejo
		return d
	eq(SaveService.load(1), OK, "migra")
	eq(GameSession.character.name, "Beto", "campo migrado")
	eq(GameSession.character.level, 1, "faltantes con valor por defecto")
	eq(GameSession.world.region, &"valle", "mundo por defecto")
	SaveService.migrations.erase(0)
	_corrupt(SaveService.path(1), JSON.stringify({"schema": 99, "character": {}, "world": {}}))
	eq(SaveService.load(1), ERR_FILE_CORRUPT, "versión futura")
	_clean()

func test_followed_quest_survives_save() -> void:
	var c := GameSession.character
	c.quests.clear()
	for q: StringName in [&"s2_herramientas", &"m2_fractura", &"contrato_huesos"]:
		c.quests[q] = {&"state": &"activa", &"step": 0, &"progress": 0}
	eq(SaveService.save(1), OK, "guardar")
	eq(SaveService.load(1), OK, "cargar")
	eq(QuestService.active_quests()[0], &"s2_herramientas", "la misión seguida sigue primera")

## Una partida de antes del continente, guardada en la ciudad, aparece en la ciudad.
func test_old_city_save_moves_with_the_city() -> void:
	var old := {"schema": 1, "world": {"region": "ciudad", "position": [10.0, 16.0, -40.0], "flags": {
		"botin_pendiente": {"a": {"region": "ciudad", "pos": [1.0, 2.0, 3.0]}, "b": {"region": "valle", "pos": [1.0, 2.0, 3.0]}},
		"santuario:ciudad/x": {"region": "ciudad", "pos": [5.0, 2.0, 100.0]}, "santuario:valle/x": {"region": "valle", "pos": [5.0, 2.0, 100.0]}}}}
	var w: Dictionary = SaveService.migrate(old).world
	eq(Continent.at(JsonUtil.vec3(w.position)), &"ciudad", "el jugador")
	eq(w.position[2], 888.0, "metros del jugador")
	eq([w.flags.botin_pendiente.a.pos[2], w.flags.botin_pendiente.b.pos[2]], [931.0, 3.0], "botín")
	eq([w.flags["santuario:ciudad/x"].pos[2], w.flags["santuario:valle/x"].pos[2]], [1028.0, 100.0], "santuarios")

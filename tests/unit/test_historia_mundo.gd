extends "res://tests/test_case.gd"
## Lo que la historia pide tiene que existir en el mundo (la campaña se trababa en m9 y m11 por piezas sin poner).


func test_duelo_de_la_ruptura() -> void:
	var arena := FileAccess.get_file_as_string("res://scenes/poi/arena_campeones.tscn")
	ok(arena.contains("duelo_ruptura.gd") and arena.contains("reach_id = &\"arena_campeones\""), "la arena tiene el duelo y su marca")
	var quest := Database.get_def(&"quest", DueloRuptura.QUEST) as QuestDefinition
	var step: QuestStep = quest.steps.filter(func(s: QuestStep) -> bool: return s.id == &"rival")[0]
	eq(step.marker, &"arena_campeones", "la marca lleva a la arena")
	for who: StringName in DueloRuptura.RIVALS:
		var foe := Database.get_def(&"enemy", DueloRuptura.RIVALS[who][0]) as EnemyDefinition
		ok(foe != null and foe.boss and foe.tags.has(step.target), "%s cuenta para el paso" % who)
		ok(Database.get_def(&"dialogue", DueloRuptura.RIVALS[who][1]) != null, "%s tiene qué decir" % who)
	eq(DueloRuptura.rival(), &"", "sin la misión no hay nadie")


func test_estratos_con_su_historia() -> void:
	for row: Array in [[3, "inscripcion_forja"], [4, "eco_arcanista"], [1, ""]]:
		var level := (load("res://src/dungeon/dungeon_builder.gd") as GDScript).new() as Node3D
		level.set(&"threaded", false)
		tree.root.add_child(level)
		await level.call(&"build", {&"seed": 7, &"stratum": row[0], &"stratum_id": StringName("estrato_%d" % row[0]), &"depth": 1, &"modifiers": []})
		var found := level.find_children("*", "Node3D", false, false).filter(func(n: Node) -> bool:
			return (n is Note and (n as Note).uid == &"inscripcion_forja") or (n is Npc and (n as Npc).npc_id == &"eco_arcanista"))
		eq(found.size(), 0 if row[1] == "" else 1, "estrato %d" % row[0])
		if not found.is_empty():
			var start: Transform3D = level.call(&"entry")
			ok((found[0] as Node3D).global_position.distance_to(start.origin) < 4.0, "junto a la entrada: se alcanza siempre")
		level.free()


func test_nucleo_final() -> void:
	ok(Database.get_def(&"dialogue", &"decision_final") != null, "la decisión existe")
	var src := FileAccess.get_file_as_string("res://src/dungeon/dungeon_builder.gd")
	ok(src.contains("NucleoHechizo.new()"), "aparece al vencer en el Vacío")

extends "res://tests/test_case.gd"

const Case := preload("res://src/world/events/case_file.gd")
const Waves := preload("res://src/world/events/waves.gd")
const Escort := preload("res://src/world/events/escort.gd")
const Chase := preload("res://src/world/events/chase.gd")
const Hunt := preload("res://src/world/events/hunt.gd")
const City := preload("res://src/world/events/lost_city.gd")
const Master := preload("res://src/world/events/master.gd")

func test_case_has_one_culprit() -> void:
	for c in 3:
		eq(Case.fits(c, range(Case.CLUES.size())), [c] as Array[int], "las pistas señalan a uno")
		ok(Case.fits(c, [0]).size() >= 1, "con una pista alcanza para dudar")
	ok(Case.culprit_of(7) != Case.culprit_of(8), "varía por semilla")

func test_waves_and_lengths() -> void:
	eq(Waves.PLANS[2].size(), 5, "cinco oleadas")
	ok(Escort.length() >= 250.0, "camino largo")
	eq(Escort.AMBUSH.size(), 3, "tres emboscadas")
	ok(Chase.pace(10.0, 20.0) > Chase.pace(80.0, 20.0), "se cansa")
	ok(Hunt.TRAIL.size() >= 8, "huellas")
	eq(Hunt.FALSE_TRAILS.size(), 2, "rastros falsos")

func test_puzzle_and_duel() -> void:
	var p := 0
	for s: int in City.ORDER:
		p = City.press_stone(p, s)
	eq(p, City.ORDER.size(), "orden correcto")
	eq(City.press_stone(1, City.ORDER[0]), 0, "error reinicia")
	eq(Master.MASTERS.size(), 6, "seis maestros")
	eq(Master.phase_of(0.2), 2, "tercera fase")
	ok(Master.hits(&"circle", Vector3.ZERO, Vector3.FORWARD, Vector3(2, 0, 0)), "dentro")
	ok(not Master.hits(&"line", Vector3.ZERO, Vector3.FORWARD, Vector3(3, 0, -4)), "al costado")

func test_jobs_save_and_abandon() -> void:
	QuestService.check_auto_start()
	ok(not Jobs.start(2), "no se cruza con el tutorial")
	GameSession.character.quests[&"m1_despertar"] = {&"state": &"completada", &"step": 0, &"progress": 0}
	GameSession.character.level = 100
	ok(Jobs.start(3), "empieza")
	Jobs.state()[&"dist"] = 120.0
	var w := WorldState.from_dict(JSON.parse_string(JSON.stringify(GameSession.world.to_dict())))
	GameSession.world = w
	eq(int(Jobs.state()[&"dist"]), 120, "sobrevive a guardar y cargar")
	Jobs.abandon()
	eq(Jobs.current(), -1, "se abandona")
	ok(Jobs.start(9), "extrema")
	var gold := GameSession.resource(&"oro")
	Jobs.complete()
	ok(GameSession.resource(&"oro") > gold, "paga")
	ok(not Jobs.available(9), "una por día")

func test_factions_and_market() -> void:
	var before := Factions.relation("Orden", "Círculo")
	Factions.help("Orden", 4)
	ok(Factions.standing("Orden") > 0 and Factions.standing("Círculo") < 0, "ayudar a una mueve a otra")
	ok(Factions.relation("Orden", "Círculo") < before, "la guerra empeora")
	GameSession.world.day = 5
	eq(Market.percent(&"consumible"), 0, "día tranquilo")
	Market.caravan(false)
	ok(Market.percent(&"consumible") > 0 and Market.stock_delta() < 0, "caravana perdida")
	ok(Market.note(&"consumible").begins_with("▲"), "flecha y motivo")

func test_every_trade_exists() -> void:
	for job: StringName in Oficio.WHO:
		ok(Oficio.MOVES.has(job), "gesto de " + job)
		for id: StringName in Oficio.WHO[job]:
			ok(Database.get_def(&"npc", id) != null, "vecino %s" % id)
	eq(Oficio.sample([[0.0, 0, 0], [1.0, 90, 0]], 0.5).x, 45.0, "interpola")

func test_work_clip_moves_the_arm() -> void:
	var bram := Npc.new()
	bram.npc_id = &"bram"
	tree.root.add_child(bram)
	bram.play(&"work")
	eq(String(bram.anim.current_animation), "oficio_herrero", "gesto propio")
	var skel := bram.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var hand := skel.find_bone("hand.r")
	var heights: Array[float] = []
	for t: float in [0.45 * 1.5, 0.62 * 1.5]:
		bram.anim.seek(t, true)
		skel.force_update_all_bone_transforms()
		var at := skel.global_transform * skel.get_bone_global_pose(hand).origin
		heights.append(at.y)
		print("mano t=%.2f %s" % [t, bram.model.global_transform.affine_inverse() * at])
	ok(heights[0] > heights[1] + 0.2, "el martillo sube y baja")
	bram.free()

class Flat:
	extends Region
	func height_at(_x: float, _z: float) -> float:
		return 0.0

## Cada escena se arma y corre unos cuadros de punta a punta sobre un piso plano.
func test_every_mission_builds_and_ticks() -> void:
	var land := Flat.new()
	var player := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(player)
	GameSession.character.level = 100
	GameSession.character.hero_class = "Ninja"
	for job in Jobs.LIST.size():
		var kind: String = Jobs.LIST[job].kind
		if kind == "":
			continue
		GameSession.world.flags.clear()
		ok(Jobs.start(job), "empieza %d" % job)
		var m := (load("res://src/world/outdoor_events.gd").SCENES[kind] as GDScript).new() as Mission
		m.land = land
		tree.root.add_child(m)
		m.build()
		player.global_position = m.ground(m.site()) + Vector3(2, 0, 0)
		if kind == "master":
			m.call(&"_challenge")
		for i in 90:
			if Jobs.current() == job:
				m.tick(0.2, player)
		ok(m.objective != "", "objetivo %d" % job)
		m.free()
		Jobs.abandon()
	player.free()
	land.free()

func test_extreme_jobs_give_a_prize() -> void:
	GameSession.character.hero_class = "Guerrero"
	for i in Jobs.LIST.size():
		if not Jobs.LIST[i].get("extreme", false):
			continue
		GameSession.world.flags.clear()
		GameSession.set_flag(&"encargo", i)
		var had := GameSession.character.inventory.size()
		Jobs.complete()
		eq(GameSession.character.inventory.size(), had + 1, "premio del encargo %d" % i)

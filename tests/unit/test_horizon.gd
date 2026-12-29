extends "res://tests/test_case.gd"

func test_terrain() -> void:
	var data := load("res://assets/regions/valle/altura.res") as TerrainData
	for point: Vector3 in [Vector3(66,16.35,-206),Vector3(232,18.55,-274),Vector3(-291,12.95,-118)]:
		var axis := Vector3(-0.378,0,-0.926) if point.x == 66 else (Vector3(0.419,0,-0.908) if point.x == 232 else Vector3(-0.892,0,-0.451))
		var levels := []
		for i in range(-10,4):
			var q := point+axis*i
			levels.append(snappedf(data.height_at(q.x,q.z)-point.y,0.1))
		ok(levels.slice(1,10).max() < 0.1,"entrada libre bajo el salto")

const DUO := preload("res://src/player/local_duo.gd")
func cleanup() -> void:
	SpellVfx.root_override = null
	super()

func test_pairs() -> void:
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	SpellVfx.root_override = p
	var duo: DUO
	for child in p.get_children():
		if child is DUO:
			duo = child
	ok(duo != null,"dúo instalado")
	var foe := EnemyFactory.spawn(&"guardian",40,Vector3.FORWARD*3,{"parent":p})
	for i in DUO.PAIRS.size():
		p.combatant.hero_class = DUO.PAIRS[i][0]
		GameSession.set_in_combat(false)
		duo.cd = 0
		duo.pair = i-1
		duo._cycle()
		eq(duo.pair,i,"selección")
		if not is_instance_valid(duo.partner):
			ok(false,"no apareció el aliado")
			return
		eq(duo.partner.combatant.hero_class,DUO.PAIRS[i][1],"clase")
		duo.activate()
		eq(duo.active,0.0,"sin ventana")
		duo._cast(SpellSpec.new(),p.combatant)
		duo.activate()
		ok(duo.cd>0 and duo.active>0,"activación")
		var result := HitResult.new()
		result.final = 5.0
		var hp := foe.combatant.health
		match i:
			0,3:
				duo._hit(foe.combatant,HitInfo.make(p.combatant,5),result)
				ok(foe.combatant.health < hp,"onda de fuego")
				var burn: Dictionary = foe.combatant.statuses.get(&"quemado" if i == 0 else &"envenenado", {})
				ok(float(burn.get("potency", 0.0)) > 0.0,"la quemadura pega")
			1:
				ok(foe.controlled(),"alucinación")
			2:
				duo._hit(p.combatant,HitInfo.make(foe.combatant,5),result)
				ok(foe.combatant.health < hp,"reflejo")
			4:
				ok(is_instance_valid(duo.lens),"singularidad")
				var shot := SpellSpec.new()
				shot.element = &"fuego"
				shot.form = &"proyectil"
				shot.damage = 10
				var missile := SpellProjectile.spawn(p.combatant,shot,p.global_position+Vector3.UP,Vector3.FORWARD)
				duo._physics_process(0.016)
				ok(duo.lens.mult > 0.15 and not missile.is_in_group(&"spell_projectiles"),"concentra proyectil")
			5:
				ok(p.combatant.procs.get(&"velo_ninja",0)>0,"ocultamiento")
		duo.leave()
		if i == 5:
			ok(not p.combatant.procs.has(&"velo_ninja"),"fin del ocultamiento")
		ok(duo.partner == null and duo.lens == null,"salida")

func test_titles() -> void:
	GameSession.character.level = 100
	GameSession.character.stats_log[&"renombre"] = 0
	Expedition.change_title()
	eq(Expedition.title_index(),0,"cerrado")
	GameSession.grant_xp(30000)
	eq(Expedition.renown_rank(),3,"renombre")
	Expedition.change_title()
	Expedition.change_title()
	eq(Expedition.title_index(),2,"título")
	Expedition.change_title()
	eq(Expedition.title_index(),0,"vuelve al inicio")
	ok(Expedition.scaling(8,3,3)>Expedition.scaling(7,3,3),"torre escalable")

func test_cave() -> void:
	var land := Region.new()
	land.piecemeal = true
	land.region_id = &"valle"
	tree.root.add_child(land)
	_nodes.append(land)
	var fall := Waterfall.new()
	fall.height = 12.6
	fall.half = 2.4
	fall.position = Vector3(66,16.35,-206)
	land.add_child(fall)
	ok(fall.reach > 5.4,"entrada tras el agua")
	eq(fall.find_children("*","Chest",true,false).size(),1,"cofre")
	ok(fall.find_children("*","StaticBody3D",true,false).size()>=11,"colisiones")

func test_forest() -> void:
	var land := Region.new()
	land.piecemeal = true
	land.region_id = &"valle"
	tree.root.add_child(land)
	_nodes.append(land)
	var terrain := Terrain.new()
	terrain.name = "Terrain"
	land.add_child(terrain)
	terrain.data = load("res://assets/regions/valle/altura.res")
	var events := preload("res://src/world/outdoor_events.gd").new()
	land.add_child(events)
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	land.add_child(p)
	p.position = Vector3(-110,land.height_at(-110,-196),-196)
	GameSession.world.hour = 22
	events._woods(land,p)
	ok(events.whispering and events.motes.emitting and GameSession.flag(&"bosque_susurros",false),"entrada nocturna")
	p.position.x += 80
	events._woods(land,p)
	ok(not events.whispering and events.motes == null,"salida")
	GameSession.character.level = 100
	var score := int(GameSession.character.stats_log.get(&"renombre",0))
	events._moon_reward(null,&"caza_lunar",true)
	events._moon_reward(null,&"caza_lunar",true)
	eq(GameSession.character.stats_log[&"renombre"],score+3500,"una recompensa al día")

func test_legacy_thresholds() -> void:
	var c := GameSession.character
	c.level = 100
	for i in range(1,CharacterStats.LEGACIES.size()):
		var threshold := int(CharacterStats.LEGACIES[i][1])*10000
		c.stats_log[&"renombre"] = threshold-1
		ok(not CharacterStats.legacy_unlocked(c,i),"requiere rango")
		c.stats_log[&"renombre"] = threshold
		ok(CharacterStats.legacy_unlocked(c,i),"legado disponible")

func test_interior_services() -> void:
	var blocks := (load("res://scenes/poi/barrios_agujas.tscn") as PackedScene).instantiate()
	var count := 0
	for lot in blocks.get_children():
		if not String(lot.name).begins_with("Interior"):
			continue
		Region._furnish(lot)
		var services := lot.get_children().filter(func(child: Node) -> bool: return child is Interactable)
		eq(services.size(),2,"servicios de "+String(lot.name))
		count += 1
	blocks.free()
	eq(count,4,"interiores nuevos")

func test_video_weather() -> void:
	var sky := Atmosphere.new()
	tree.root.add_child(sky)
	_nodes.append(sky)
	var w := GameSession.world
	var previous := bool(SettingsService.get_value(&"video",&"dynamic_weather"))
	SettingsService.set_value(&"video",&"dynamic_weather",true)
	sky.set_weather(&"tormenta",0.0)
	SettingsService.set_value(&"video",&"dynamic_weather",false)
	eq(sky.clima,&"despejado","despeja al apagar")
	eq(w.weather,&"despejado","mundo despejado")
	sky.set_weather(&"nieve")
	eq(sky.clima,&"despejado","ignora nieve")
	var saved := WorldState.from_dict(w.to_dict())
	eq(saved.weather,&"despejado","carga despejada")
	SettingsService.set_value(&"video",&"dynamic_weather",true)
	eq(sky.clima,&"nieve","restaura clima actual")
	eq(saved.weather,&"nieve","preserva pronóstico")
	SettingsService.set_value(&"video",&"dynamic_weather",previous)

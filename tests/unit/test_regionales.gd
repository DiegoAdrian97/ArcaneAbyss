extends "res://tests/test_case.gd"

func test_siluetas_y_ataques() -> void:
	var bodies := {}
	var skills := {}
	for zone in ["hielo","pantano","vacio","laton"]:
		for kind in ["acechador","esbirro_oseo","guardian","espectro","invocador","hechicero"]:
			if zone == "laton" and kind in ["acechador","hechicero"]:
				continue
			var id := StringName(kind+"_"+zone)
			var d := Database.get_def(&"enemy", id) as EnemyDefinition
			ok(d != null, String(id))
			if not d: continue
			var root := EnemyFactory._model(d,1.85)
			var copy := EnemyFactory._model(d,1.85)
			var sk := root.find_child("Skeleton3D",true,false) as Skeleton3D
			var own: String = zone if zone == "laton" else "*" # el latón se arma en código; lo demás viene de Blender
			var body := func(from: Node) -> MeshInstance3D: return from.find_children(own,"MeshInstance3D",true,false).filter(func(n: Node) -> bool: return n.name != &"elite")[0]
			var mi: MeshInstance3D = body.call(sk)
			ok(mi != null and mi.visible, "cuerpo "+String(id))
			if mi:
				ok(not bodies.has(mi.mesh), "malla exclusiva "+String(id))
				bodies[mi.mesh] = id
				ok(mi.mesh == body.call(copy).mesh and sk != copy.find_child("Skeleton3D",true,false), "malla compartida y poses independientes")
				var mat := mi.get_active_material(0)
				for key in ["orm_tex","normal_tex","albedo_tex"]:
					ok(mat is StandardMaterial3D and mat.albedo_texture and mat.normal_texture and mat.roughness_texture if zone != "laton" else (mat as ShaderMaterial).get_shader_parameter(key) is Texture2D, key)
				ok(zone != "laton" or mi.skin.get_bind_count()==sk.get_bone_count(), "huesos "+String(id))
			for a in d.attacks:
				ok(not skills.has(a.id), "ataque exclusivo "+String(a.id))
				skills[a.id] = id
				ok(a.range>0 and a.cooldown>0, String(a.id))
			for unit in d.summons:
				ok(String(unit).ends_with("_"+zone) and Database.get_def(&"enemy",unit)!=null,"invoca fauna local")
			root.free()
			copy.free()
	eq(bodies.size(),22,"cuerpos regionales")

func test_patrullas() -> void:
	var zones := {}
	for zone in ["valle","ciudad","marjal","cordillera"]:
		var group := (load("res://scenes/poi/patrullas_"+zone+".tscn") as PackedScene).instantiate()
		for sp: EnemySpawner in group.find_children("*","EnemySpawner",true,false):
			for base in sp.enemy_ids:
				var id := EnemySpawner.regional_id(zone,base)
				ok(zones.get(id,zone)==zone, "patrulla compartida "+String(id))
				zones[id]=zone
				ok(Database.get_def(&"enemy",id)!=null,"definición "+String(id))
		group.free()
	ok(zones.size()>15,"población de las cuatro regiones")

func test_encargos() -> void:
	var cases := {
		&"a21_cosecha": &"bandolero", &"a20_catarata": &"espectro", &"a6_cantera": &"guardian",
		&"a23_invernadero": &"guardian_musgo", &"contrato_invocadores": &"invocador",
		&"contrato_magos": &"hechicero", &"contrato_vacio": &"espectro_vacio"
	}
	for id: StringName in cases:
		var q := Database.get_def(&"quest",id) as QuestDefinition
		var first := 0
		while q.steps[first].type != &"kill":
			first += 1
		var target := EnemySpawner.regional_id(&"ciudad",cases[id])
		eq(q.steps[first].target,target,"objetivo del diario "+String(id))
		GameSession.character.quests[id] = {&"state": &"activa", &"step": first, &"progress": 0}
		EventBus.enemy_killed.emit({"id":target,"tags":[],"archetype":&"prueba"})
		ok(QuestService.state(id)==&"completada" or QuestService.progress(id)>0 or GameSession.character.quests[id].step>first,"contabiliza "+String(id))

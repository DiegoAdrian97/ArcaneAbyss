extends "res://tests/test_case.gd"

func test_wardrobe() -> void:
	var count := 0
	for d: EnemyDefinition in Database.all(&"enemy"):
		if d.boss:
			continue
		var model := EnemyFactory._model(d,1.85)
		if model.has_meta(&"cuerpo_nuevo"):
			count += 1
			model.free()
			continue
		var kit := model.find_child("Insignias",true,false) as MeshInstance3D
		var label := String(d.id)
		ok(kit != null,label + " equipado")
		if kit:
			eq(kit.mesh.get_surface_count(),1,label + " una superficie")
			eq(kit.skin.get_bind_count(),2,label + " articulado")
			var sk := kit.get_parent() as Skeleton3D
			ok(sk.get_bone_name(kit.skin.get_bind_bone(0)) == &"chest",label)
			ok(sk.get_bone_name(kit.skin.get_bind_bone(1)) == &"head",label)
			var finished := false
			for part in EnemyFx.meshes(model):
				if part != kit and part.get_active_material(0) and part.get_active_material(0).resource_name.begins_with("Regalia_"):
					finished = true
			ok(finished,label + " acabado")
			var original := kit.mesh
			preload("res://src/enemies/regalia.gd").promote(model,d)
			ok(original != kit.mesh,label + " adorno de elite")
			eq(kit.mesh.get_surface_count(),1,label + " lote de elite")
			count += 1
		model.free()
	print("Atuendos comprobados: ",count)
	ok(count >= 40,"catalogo completo")

func test_isolation() -> void:
	var unit := Database.get_def(&"enemy",&"guardia_orden") as EnemyDefinition
	var normal := EnemyFactory._model(unit,1.85)
	var copy := unit.duplicate() as EnemyDefinition
	copy.boss = true
	var untouched := EnemyFactory._model(copy,1.85)
	ok(not untouched.find_child("Insignias",true,false),"modelo compartido intacto")
	untouched.free()
	normal.free()

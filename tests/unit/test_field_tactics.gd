extends "res://tests/test_case.gd"

const BOOK := preload("res://src/ui/ayuda.gd")

func test_residue() -> void:
	for element in SpellVfx.Art.FAMILIES:
		var n := VfxNode.new()
		SpellVfx.Art.residue(n,element,1.0,Vector3.UP)
		var batch := n.get_child(0) as MultiMeshInstance3D
		ok(batch.multimesh.instance_count <= 24 and batch.transform.is_finite(),"lote "+element)
		n.advance(0.15)
		ok(batch.visible,"visible "+element)
		n.advance(0.85)
		ok(not batch.visible,"fin "+element)
		n.free()

func test_book() -> void:
	var lunar := Database.get_def(&"enemy",&"espectro_nocturno") as EnemyDefinition
	ok(lunar != null,"Vigilia lunar")
	if lunar:
		var page := BOOK.dossier(lunar)
		ok("Eclipse Lunar" in page and "Velo" in page,page)
		ok("radio 5 m" in page and "Esencia arcana ×1 (20 %)" in page, page)
	var guard := BOOK.dossier(Database.get_def(&"enemy",&"guardian"))
	ok("Yunque y Martillo (nivel 4+)" in guard and "×1–3 (35 %)" in guard,guard)
	for foe: EnemyDefinition in Database.all(&"enemy"):
		ok("Bot" in BOOK.dossier(foe),String(foe.id))

func test_team() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	_nodes.append(root)
	var squad: Array[Enemy] = []
	for id: StringName in [&"adepto_circulo",&"bandolera",&"bandolero",&"guardian",&"espectro"]:
		var foe := EnemyFactory.spawn(id,5,Vector3(5.0,0,squad.size()*0.55),{"parent":root,"state":&"persecucion"})
		squad.append(foe)
	for foe in squad:
		foe.target = squad[4].combatant
	squad[1].combatant.health = squad[1].combatant.max_health()*0.55
	squad[2].combatant.health = squad[2].combatant.max_health()*0.2
	var previous := squad[2].combatant.health
	var other := squad[1].combatant.health
	squad[0]._tactics(Vector3.ZERO,5.0)
	ok(squad[2].combatant.health > previous and squad[1].combatant.health == other,"prioridad de cura")
	squad[3]._tactics(Vector3.ZERO,5.0)
	ok(squad[2]._can_guard(),"proteccion cercana")
	squad[3].position.x += 8.0
	ok(not squad[2]._can_guard(),"proteccion fuera de alcance")

func test_lunar() -> void:
	var s := EnemySpawner.new()
	s.spawner_id = &"valle/bosque_test"
	s.enemy_ids = [&"acechador"]
	var root := Node3D.new()
	tree.root.add_child(root)
	_nodes.append(root)
	root.add_child(s)
	var hour := GameSession.world.hour
	GameSession.world.hour = 12
	ok(not s._spawn_one(s.count),"sin espectro de dia")
	GameSession.world.hour = 23
	ok(s._spawn_one(s.count),"aparicion nocturna")
	if not s.alive.is_empty():
		eq(s.alive[0].def.id,&"espectro_nocturno","variante")
		ok(not s._spawn_one(s.count),"sin duplicar")
	GameSession.world.hour = hour

func test_break_channel() -> void:
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	var e := EnemyFactory.spawn(&"guardian",5,Vector3.FORWARD*3,{"parent":p})
	var r := HitResult.new()
	var a := {"shape":"charge"}
	p.caster.channel = SpellRay.new()
	p.add_child(p.caster.channel)
	e.on_dealt(r,p.combatant,a)
	ok(is_instance_valid(p.caster.channel),"sin impacto no corta")
	r.final = 10.0
	e.on_dealt(r,p.combatant,a)
	ok(p.caster.channel == null,"carga interrumpe")
	p.caster.channel = SpellRay.new()
	p.add_child(p.caster.channel)
	e.on_dealt(r,p.combatant,a)
	ok(is_instance_valid(p.caster.channel),"espera antes de volver a cortar")

func test_flank() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	_nodes.append(root)
	var victim := EnemyFactory.spawn(&"guardian",3,Vector3.ZERO,{"parent":root})
	var fighters: Array[Enemy] = []
	for i in 3:
		var foe := EnemyFactory.spawn(&"bandolero",3,Vector3.RIGHT*6,{"parent":root,"state":&"persecucion"})
		foe.target = victim.combatant
		fighters.append(foe)
	var sides := []
	for foe in fighters:
		foe._tactics(Vector3.ZERO,6.0)
		sides.append(signf(foe._tactical_goal.z))
	ok(0.0 in sides and 1.0 in sides and -1.0 in sides,"centro y ambos flancos")
	var guard := victim.def.affinities()
	ok(guard[&"electricidad"] < 0 and guard[&"fuego"] > 0,"coraza")

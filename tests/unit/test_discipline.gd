extends "res://tests/test_case.gd"
const KIT := preload("res://src/magic/class_kit.gd")
const GRIMOIRE := preload("res://src/ui/grimorio.gd")

func _hero(role: String) -> Player:
	GameSession.character.hero_class = role
	GameSession.character.level = 50
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	SpellVfx.root_override = p
	return p

func cleanup() -> void:
	SpellVfx.root_override = null
	super()

func test_school() -> void:
	var p := _hero("Guerrero")
	for role: String in KIT.PATHS:
		GameSession.character.hero_class = role
		p.combatant.hero_class = role
		GameSession.set_flag(&"escuela_091",0)
		var menu := GRIMOIRE.new()
		menu.setup({"tab":"escuela"})
		tree.root.add_child(menu)
		ok(menu.body.get_child_count()>0,"escuela "+role)
		menu.free()
		var sequence: Array = Player.Discipline.LESSONS[role][2]
		for i in sequence:
			var s := SpellSpec.new()
			s.role = role
			s.key = KIT.key(role,i)
			p.discipline._cast(s,p.combatant)
		eq(GameSession.flag(&"escuela_091"),sequence.size(),role)

func test_shapes() -> void:
	var p := _hero("Druida")
	for i in 5:
		var shape := preload("res://src/player/wild_shape.gd").new()
		p.add_child(shape)
		shape.build(i)
		shape._process(0.1)
		ok(shape.torso.get_child_count()>=1,"modelo "+str(i))
		shape.free()
		if i < 4:
			p.discipline.chosen = i
			p.discipline.ready_at = 0
			p.combatant.refill()
			p.discipline.use()
			p.discipline._physics_process(0.02)
			ok(p.transformed(),"forma "+str(i))
			p.discipline.end_form()
			ok(not p.transformed(),"revertir")

func test_rig() -> void:
	var e := EnemyFactory.spawn(&"esbirro_oseo",5,Vector3.ZERO,{"parent":tree.root})
	_nodes.append(e)
	ok(preload("res://src/enemies/fall_rig.gd").begin(e,Vector3.FORWARD),"activar huesos")
	await tree.physics_frame
	await tree.physics_frame
	var bones := e.model.find_children("*","PhysicalBone3D",true,false)
	ok(bones.size()>8,"articulaciones")
	for bone: PhysicalBone3D in bones:
		ok(bone.is_simulating_physics() and bone.global_transform.is_finite(),"simulacion "+bone.bone_name)

func test_actions() -> void:
	var p := _hero("Guerrero")
	var c := p.combatant
	var e := EnemyFactory.spawn(&"esbirro_oseo",20,Vector3.FORWARD*2,{"parent":tree.root})
	_nodes.append(e)
	var foe := e.combatant
	var h := HitInfo.make(c,1.0,&"fisico",[&"arma"])
	var r := HitResult.new()
	r.final = 1.0
	for i in 3:
		p.discipline._impact(foe,h,r)
	ok(foe.procs.has(&"abierto"),"postura rota")
	var before := foe.health
	p.discipline.use()
	ok(foe.health<before,"remate")
	c.hero_class = "Asesino"
	p.discipline.ready_at = 0
	p.discipline.use()
	ok(foe.procs.has(&"vital"),"marca")
	c.hero_class = "Arcano"
	p.discipline.ready_at = 0
	p.discipline.use()
	ok(c.procs.has(&"exceso"),"exceso")
	c.hero_class = "Ninja"
	p.discipline.ready_at = 0
	p.discipline.use()
	var incoming := HitInfo.make(foe,10)
	ok(c.receive(incoming).dodged and c.procs.has(&"velo_ninja"),"sustitucion")
	c.hero_class = "Mentalista"
	p.discipline.ready_at = 0
	p.discipline.use()
	ok(e.controlled(),"dominio")
	var second := EnemyFactory.spawn(&"esbirro_oseo",20,Vector3.FORWARD*3,{"parent":tree.root})
	_nodes.append(second)
	var hp := second.combatant.health
	p.discipline.use()
	ok(second.combatant.health<hp,"ataque del dominado")


func test_progression_and_motion() -> void:
	var p := _hero("Arcano")
	var ch := GameSession.character
	var signatures := {}
	for role: String in KIT.PATHS:
		ch.hero_class = role
		p.combatant.hero_class = role
		for idx in 30:
			var key := KIT.key(role,idx)
			ch.level = KIT.LEVELS[idx]-1
			ok(not KIT.allowed(ch,key),"bloqueada "+key)
			ch.level += 1
			ok(KIT.allowed(ch,key),"desbloqueada "+key)
			var parts := String(key).split(".")
			var s := SpellFactory.build(parts[0],parts[1],parts[2],p.combatant,ch)
			p.body.technique(s)
			p.viewmodel.gesture(s)
			p.body.advance(0.016)
			ok(p.body._pose_angle.is_finite() and p.viewmodel._cast_timer > 0,"gesto "+key)
			signatures[str(p.body._pose_angle)+str(p.viewmodel._cast_sweep)] = true
		for path: String in KIT.PATHS[role]:
			ch.combat_path = path
			GameSession.buffs.erase(&"ritmo_clase")
			var seq: Array = KIT.GUIDE[path][2]
			for idx in seq:
				var spell := SpellSpec.new()
				spell.path = path
				spell.role = role
				p.caster._sequence(spell,idx)
			ok(GameSession.buffs.has(&"ritmo_clase"),"combo "+path)
	eq(signatures.size(),180,"perfiles de movimiento")


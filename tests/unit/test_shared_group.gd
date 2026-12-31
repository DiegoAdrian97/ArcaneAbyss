extends "res://tests/test_case.gd"
const Duel := preload("res://src/multiplayer/duel.gd")
var old_net := {}
var old_pair: Array[int] = []
var old_world: World

func reset() -> void:
	super()
	old_net = {"id":Coop.net.local_id,"viewing":Coop.net.viewing,"poses":Coop.net.poses.duplicate(true),"members":Coop.net.members.duplicate(true),"expires":Coop.shared.expires,"replicas":Coop.shared.replicas.duplicate()}
	old_pair.assign(Coop.duel.pair)
	old_world = World.current

func cleanup() -> void:
	Coop.net.local_id = old_net.id
	Coop.net.viewing = old_net.viewing
	Coop.net.poses = old_net.poses
	Coop.net.members = old_net.members
	Coop.shared.expires = old_net.expires
	Coop.shared.replicas = old_net.replicas
	Coop.duel.pair.assign(old_pair)
	Coop.story.sheet = null
	Coop.story.flags.clear()
	Coop.story.environment.clear()
	World.current = old_world
	super()

func _player_at(pos := Vector3.ZERO) -> Combatant:
	var body := CharacterBody3D.new()
	body.position = pos
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(GameSession.stats,1,Combatant.Faction.PLAYER)
	body.add_child(c)
	tree.root.add_child(body)
	_nodes.append(body)
	GameSession.player = body
	return c

func test_host_campaign_is_temporary() -> void:
	GameSession.character.quests.clear()
	GameSession.character.quests[&"m2_fractura"] = {&"state":&"activa",&"step":0,&"progress":0}
	var original := GameSession.character.to_dict()
	Coop.net.local_id = 2
	Coop.net.viewing = true
	Coop.shared.expires = Time.get_ticks_msec()+10000
	Coop.story.sheet = CharacterState.new()
	Coop.story.sheet.quests[&"m1_despertar"] = {&"state":&"activa",&"step":0,&"progress":2}
	Coop.story.expires = Time.get_ticks_msec()+10000
	Coop.story.flags[&"tutorial_pendiente"] = false
	eq(QuestService.active_quests(),[&"m1_despertar"],"invitado consulta misión anfitriona")
	eq(QuestService.progress(&"m1_despertar"),2,"mismo contador")
	QuestService.notify(&"collect",&"oro",100)
	eq(GameSession.character.to_dict(),original,"no modifica ni guarda la campaña propia")
	Coop.story.sheet = null
	eq(QuestService.active_quests(),[&"m2_fractura"],"al salir recupera su campaña")

class RadarEnemy extends Enemy:
	func _ready() -> void:
		add_to_group(&"enemies")
	func is_dead() -> bool:
		return false

func test_radar_uses_visible_replica() -> void:
	_player_at()
	var world := World.new()
	var level := Node3D.new()
	tree.root.add_child(level)
	world.level_root = level
	World.current = world
	_nodes.append(world)
	_nodes.append(level)
	var local := RadarEnemy.new()
	local.combatant = EnemyCombatant.new()
	local.combatant.set_meta("coop_suspended",true)
	local.add_child(local.combatant)
	local.position.x = 8
	level.add_child(local)
	var remote := Node3D.new()
	remote.position.x = 25
	level.add_child(remote)
	Coop.net.local_id = 2
	Coop.net.viewing = true
	Coop.shared.expires = Time.get_ticks_msec()+10000
	Coop.shared.replicas = {8:remote}
	var radar := HudRadar.new()
	radar._sheets[&"continente"] = null
	tree.root.add_child(radar)
	_nodes.append(radar)
	radar.collect()
	var enemies := radar.marks.filter(func(d):return d.kind==&"enemigo")
	eq(enemies.size(),1,"un solo punto para el enemigo remoto")
	eq(enemies[0].node,remote,"el punto sigue el modelo que se ve")
	eq((enemies[0].node as Node3D).global_position.x,25.0,"sin posición de la simulación oculta")

func test_only_the_duel_pair_can_damage() -> void:
	var a := _player_at()
	var b := actor(Combatant.Faction.PLAYER)
	b.peer_id = 2
	var observer := actor(Combatant.Faction.PLAYER)
	observer.peer_id = 3
	Coop.net.local_id = 1
	Coop.duel.pair.assign([1,2])
	ok(MagicUtil.can_hit(a,b),"la pareja puede golpearse")
	ok(Coop.duel.rival(2) and not Coop.duel.rival(3),"solo el rival bloquea el paso")
	var remote_hp := b.health
	b.receive(HitInfo.make(a,10,&"fisico"))
	ok(b.health<remote_hp,"el anfitrión daña al invitado en la simulación del duelo")
	var local_hp := a.health
	a.receive(HitInfo.make(b,10,&"fisico"))
	ok(a.health<local_hp,"el invitado daña al anfitrión")
	ok(not MagicUtil.can_hit(observer,a),"observador no puede golpear")
	ok(not MagicUtil.can_hit(a,observer),"luchador no puede golpear al observador")
	var before := a.health
	a.receive(HitInfo.make(observer,20,&"fisico"))
	eq(a.health,before,"resolutor bloquea daño de terceros")
	ok(not MagicUtil.can_support(observer,a),"no puede curar desde afuera")
	ok(MagicUtil.can_support(a,a),"puede usar su autocuración")
	Coop.duel.pair.clear()
	ok(not MagicUtil.can_hit(a,b),"termina el permiso PvP")

func test_guest_duel_visibility_and_collision() -> void:
	var pose := [1,"valle",Vector3.RIGHT,0.0,1.0,0,false,[],true]
	_player_at()
	Coop.net.local_id = 2
	Coop.duel.pair.assign([2,3])
	Coop.net.poses[3] = pose
	var previous_zone := Coop.zone
	Coop.zone = "valle"
	Coop._physics_process(0.0)
	ok(Coop.duel.concealed(3,pose),"el rival en sigilo desaparece")
	ok(Coop.duel_body.get_collision_layer_value(Player.DUEL_LAYER),"el sigilo conserva la colisión")
	pose[8] = false
	ok(not Coop.duel.concealed(3,pose),"al salir del sigilo reaparece")
	pose[8] = true
	Coop.net.local_id = 1
	ok(not Coop.duel.concealed(3,pose),"el anfitrión espectador sigue viendo al grupo")
	Coop.net.local_id = 2
	Coop.duel.pair.clear()
	Coop._physics_process(0.0)
	eq(Coop.duel_body.collision_layer,0,"el fin del duelo desactiva la colisión")
	ok(not Coop.duel.concealed(3,pose),"en cooperativo vuelve a verse")
	Coop.zone = previous_zone

func test_group_hud_and_red_plates_load() -> void:
	var hud := preload("res://src/ui/party_hud.gd").new()
	hud.bind(Coop)
	_nodes.append(hud)
	var plate := preload("res://src/ui/party_plate.gd").new()
	tree.root.add_child(plate)
	_nodes.append(plate)
	plate.update_info("Rival",0.5,true)
	eq(plate.tag.text,"Rival","nombre visible")
	eq(plate.tag.modulate,Color("ff5757"),"nombre rojo")
	eq(plate.image.get_pixel(10,4),Color("e34444"),"barra roja")
	plate.update_info("Aliado",0.8,false)
	eq(plate.tag.modulate,Color("c7e9df"),"recupera color de aliado")

class GroupNet extends Node:
	signal group_request(id: int,f: String,a: String,d: Dictionary)
	signal group_update(f: String,a: String,d: Dictionary)
	signal changed
	var local_id := 1
	var viewing := true
	var viewers := {2:true,3:true}
	var members := {1:{"name":"A"},2:{"name":"B"},3:{"name":"Observador"}}
	var poses := {1:[0,"valle",Vector3.ZERO,0.0,1.0,0],2:[0,"valle",Vector3.ONE,0.0,1.0,0],3:[0,"valle",Vector3(2,0,0),0.0,1.0,0]}
	var sent := []
	func tell_group(id,f,a,d): sent.append([id,f,a,d.duplicate(true)])
	func in_encounter(_id,_zone): return true

class NativeMap extends RefCounted:
	var casters := {}
	func get_caster(id: int) -> SpellCaster:
		return casters.get(id)

class GroupOwner extends Node:
	var zone := "valle"
	var shared := {"expires":99999999}
	var rescue := {"deadlines":{}}
	var trade := {"desk":{}}
	var native := NativeMap.new()

func test_duel_needs_the_invited_player_acceptance() -> void:
	var a := _player_at()
	var b := actor(Combatant.Faction.PLAYER)
	b.peer_id = 2
	var observer := actor(Combatant.Faction.PLAYER)
	observer.peer_id = 3
	var n := GroupNet.new()
	var owner_ := GroupOwner.new()
	var caster := SpellCaster.new()
	caster.combatant = b
	owner_.native.casters[2] = caster
	_nodes.append(caster)
	var d := Duel.new()
	_nodes.append(n)
	_nodes.append(owner_)
	_nodes.append(d)
	d.bind(n,owner_)
	d._request(1,"duel","challenge",{"target":2})
	eq(d.pair.size(),0,"desafiar no activa PvP")
	d._request(3,"duel","accept",{})
	eq(d.pair.size(),0,"un espectador no puede aceptar")
	d._request(2,"duel","accept",{})
	eq(d.pair,[1,2],"activa solo la pareja invitada")
	ok(d.allowed(a,b),"rival válido")
	ok(not d.allowed(a,observer),"excluye al tercero")
	var before := a.health
	d.finish("Final")
	ok(d.pair.is_empty(),"desactiva al terminar")
	eq(a.health,before,"no mata al terminar")

class MirrorNpc extends Npc:
	func _ready() -> void:
		_home = global_transform
		def = NpcDefinition.new()
		def.id = npc_id
		model = Node3D.new()
		add_child(model)
		talk_area = TalkArea.new()
		add_child(talk_area)
		add_to_group(&"npcs")
	func apply_routine(_hour: float,_teleport := false) -> void:
		pass

func test_npc_pose_comes_from_the_host_and_restores() -> void:
	var n := GroupNet.new()
	n.local_id = 2
	var owner_ := GroupOwner.new()
	var scene := preload("res://src/multiplayer/shared_npcs.gd").new()
	_nodes.append(n)
	_nodes.append(owner_)
	_nodes.append(scene)
	tree.root.add_child(scene)
	scene.bind(n,owner_)
	scene.zone = "valle"
	var npc := MirrorNpc.new()
	npc.npc_id = &"ysra"
	npc.position = Vector3(20,0,0)
	tree.root.add_child(npc)
	_nodes.append(npc)
	var key := scene.key(npc)
	var target := Transform3D(Basis.IDENTITY,Vector3(8,0,3))
	scene._receive("scene","npcs",{"zone":"valle","center":Vector3.ZERO,"vitals":{},"rows":[{"key":key,"id":"ysra","transform":target,"model":Transform3D.IDENTITY,"talk":Vector3.ZERO,"clip":"","time":0.0,"look":{},"marker":"entrega"}]})
	scene._process(0.1)
	eq(npc.global_transform,target,"mismo lugar que el anfitrión")
	ok(not npc.is_physics_processing(),"no ejecuta una rutina propia")
	eq(npc.marker_kind,&"entrega","mismo marcador de misión")
	scene.clear()
	eq(npc.global_position,Vector3(20,0,0),"restaura el NPC local al salir")

func test_enemy_health_scales_without_healing() -> void:
	var n := GroupNet.new()
	var scaling := preload("res://src/multiplayer/enemy_scaling.gd").new()
	_nodes.append(n)
	_nodes.append(scaling)
	scaling.bind(n)
	var e := RadarEnemy.new()
	var c := EnemyCombatant.new()
	var st := StatBlock.new()
	st.set_base(&"vida_max",100)
	c.setup(st,1,Combatant.Faction.ENEMY)
	e.combatant = c
	e.add_child(c)
	_nodes.append(e)
	c.health = 50
	for count in range(1,5):
		n.members.clear()
		for id in range(1,count+1):
			n.members[id] = {}
		scaling.apply(e)
		eq(c.max_health(),100.0*(1+0.5*(count-1)),"vida con %d jugadores" % count)
		eq(c.health/c.max_health(),0.5,"conserva daño recibido")
		scaling.apply(e)
		eq(c.health/c.max_health(),0.5,"no acumula multiplicadores")

func test_environment_follows_host_without_overwriting_save() -> void:
	GameSession.world.hour = 10.0
	GameSession.world.day = 4
	GameSession.world.forecast = &"despejado"
	Coop.net.local_id = 2
	Coop.net.viewing = true
	Coop.shared.expires = Time.get_ticks_msec()+10000
	Coop.story.sheet = CharacterState.new()
	Coop.story.expires = Time.get_ticks_msec()+10000
	Coop.story.environment = {"hour":22.0,"day":8,"weather":"lluvia"}
	eq(GameSession.world.hour,22.0,"misma hora")
	eq(GameSession.world.day,8,"mismo día")
	eq(GameSession.world.weather,&"lluvia","mismo clima")
	GameSession.world.hour += 1.0
	eq(GameSession.world.hour,22.0,"no deriva el reloj del invitado")
	eq(GameSession.world.to_dict().hour,10.0,"guarda su reloj propio")
	Coop.story.sheet = null
	eq(GameSession.world.hour,22.0,"un cuadro tardío no vuelve al cielo propio")
	Coop.net.viewing = false
	eq(GameSession.world.hour,10.0,"recupera su hora al salir")

func test_guest_keeps_own_mount() -> void:
	GameSession.set_flag(&"montura_caballo",true)
	Coop.net.local_id = 2
	Coop.net.viewing = true
	Coop.shared.expires = Time.get_ticks_msec()+10000
	Coop.story.sheet = CharacterState.new()
	Coop.story.expires = Time.get_ticks_msec()+10000
	Coop.story.flags = {}
	ok(Mounts.owned(&"caballo"),"la montura es del personaje, no de la campaña anfitriona")

func test_remote_mount_is_drawn() -> void:
	var Mirror := preload("res://src/multiplayer/mount_mirror.gd")
	var body := PlayerBody.new()
	tree.root.add_child(body)
	_nodes.append(body)
	body.manual_animation()
	var at := Transform3D(Basis(Vector3.UP,0.5),Vector3(3,0,2))
	var state := ["caballo",true,at,Transform3D(Basis.IDENTITY,Vector3(0,0.6,0)),"walk",0.2,1.0,false,"",0.0]
	ok(Mirror.valid(state),"estado válido")
	ok(not Mirror.valid(["dragon",true,at,at,"walk",0.0,1.0,false,"",0.0]),"animal inventado se rechaza")
	ok(not Mirror.valid(["caballo",true]),"paquete corto se rechaza")
	var huge := state.duplicate()
	huge[2] = Transform3D(Basis.from_scale(Vector3(1000,0.001,1)),Vector3.ZERO)
	ok(not Mirror.valid(huge),"animal deformado se rechaza")
	ok(Mirror.show(body,state,0.05),"va montado")
	var look := body.get_meta("mount") as MountLook
	ok(look!=null and look.global_position.is_equal_approx(at.origin),"el animal está donde lo dice el dueño")
	ok(body.global_position.distance_to(at.origin+Vector3(0,0.6,0))<0.01,"el jinete va en la silla")
	ok(not Mirror.show(body,[],0.05),"al bajar deja de ir montado")
	ok(not body.has_meta("mount") and not body.reins,"sin animal ni riendas")

func test_remote_body_swings_arm() -> void:
	var body := PlayerBody.new()
	tree.root.add_child(body)
	_nodes.append(body)
	var skeleton := body.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	body.play(&"idle")
	body.advance(0.05)
	var arm := skeleton.find_bone("upperarm.r")
	if arm < 0:
		arm = skeleton.find_bone("upperarm_r")
	var before := skeleton.get_bone_global_pose(arm).basis
	body.swing("light",0)
	body.advance(0.19)
	ok(not before.is_equal_approx(skeleton.get_bone_global_pose(arm).basis),"el golpe ajeno mueve el brazo")

func test_dialogue_receives_host_text_and_close() -> void:
	var npc := Database.get_def(&"npc",&"ysra") as NpcDefinition
	var def := Database.get_def(&"dialogue",npc.dialogue) as DialogueDefinition
	ok(def!=null,"diálogo anfitrión existe")
	Coop.net.local_id = 2
	Coop.net.viewing = true
	Coop.shared.expires = Time.get_ticks_msec()+10000
	Coop.story.sheet = CharacterState.new()
	Coop.story.expires = Time.get_ticks_msec()+10000
	Coop.story._receive("story","dialogue_view",{"npc":"ysra","dialogue":String(def.id),"node":String(def.node().get("id","")),"shared_text":"Texto exacto del anfitrión"})
	eq(UiManager.current,&"dialogo","abre la misma conversación")
	eq((UiManager._screen.get("_text") as Label).text,"Texto exacto del anfitrión","sin saludo aleatorio local")
	Coop.story._receive("story","dialogue_view",{})
	eq(UiManager.current,&"","cierre compartido")

func test_dialogue_ignores_frames_after_leaving_shared_mode() -> void:
	UiManager.close_all()
	Coop.net.local_id = 2
	Coop.net.viewing = false
	Coop.story._receive("story","dialogue_view",{"npc":"ysra","dialogue":"ysra","shared_text":"Antiguo"})
	eq(UiManager.current,&"","no abre una conversación atrasada")
	Coop.story.revision = 42
	Coop.story.conversation_stamp = 100
	Coop.net.local_id = 0
	Coop.story._session()
	eq(Coop.story.revision,0,"otra sala puede comenzar desde revisión cero")
	eq(Coop.story.conversation_stamp,0,"otra conversación se transmite")

func test_dialogue_rejects_unoffered_rewards_and_closes_for_everyone() -> void:
	_player_at()
	var n := GroupNet.new()
	var owner_ := GroupOwner.new()
	var story := preload("res://src/multiplayer/shared_story.gd").new()
	_nodes.append(n)
	_nodes.append(owner_)
	_nodes.append(story)
	tree.root.add_child(story)
	story.bind(n,owner_)
	var npc := MirrorNpc.new()
	npc.npc_id = &"ysra"
	tree.root.add_child(npc)
	npc.def = Database.get_def(&"npc",&"ysra") as NpcDefinition
	_nodes.append(npc)
	var def := Database.get_def(&"dialogue",npc.def.dialogue) as DialogueDefinition
	UiManager.open(&"dialogo",{"npc":&"ysra","dialogue":def.id})
	var panel: Node = UiManager._screen
	var node: Dictionary = panel.get("_node")
	var before := GameSession.resource(&"oro")
	story._request(2,"story","dialogue",{"revision":0,"npc":"ysra","dialogue":String(def.id),"node":String(node.get("id","")),"option":{"text":"Inventada","effects":[{"type":"resource","id":"oro","value":999999}]}})
	eq(GameSession.resource(&"oro"),before,"solo admite una opción ofrecida por el anfitrión")
	story._request(2,"story","close_dialogue",{"revision":0})
	eq(UiManager.current,&"","el cierre se ejecuta en el anfitrión")
	ok(n.sent.any(func(e): return e[2]=="dialogue_view" and e[3].is_empty()),"publica el cierre a los invitados")

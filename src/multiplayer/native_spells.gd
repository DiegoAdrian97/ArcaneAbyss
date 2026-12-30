extends Node3D
## Un actor sin entrada ni cámara por participante. Nunca sustituye a GameSession.player.
var net
var view
var actors := {}
var sheets := {}
var elapsed := 0.0
var previous := 0
var guest: Combatant
var resend := 0.0

func _set_guest(next: Combatant) -> void:
	if is_instance_valid(guest) and guest != next:
		guest.remove_meta("coop_guest")
	guest = next
	if guest:
		guest.set_meta("coop_guest",true)

var region := ""
var visuals := preload("res://src/multiplayer/spell_mirror.gd").new()

func bind(channel: Node, world: Node) -> void:
	net = channel
	view = world
	add_child(visuals)
	visuals.bind(net,view)
	net.kit_received.connect(_kit)
	net.channel_received.connect(_aim)
	net.restored.connect(_restore)
	net.changed.connect(_prune)
	EventBus.coop_ultimate.connect(_ultimate)
	EventBus.peer_gain.connect(_gain)

func _gain(id: int,hp: float,mp: float) -> void:
	if net.local_id == 1 and net.in_encounter(id,region):
		net.restore(id,hp,mp,-1.0)

func _prune() -> void:
	if not net.viewing:
		_set_guest(null)
		previous = 0
	for id: int in actors.keys():
		if not net.members.has(id):
			_drop(id)
	for id: int in sheets.keys():
		if not net.members.has(id):
			sheets.erase(id)

func _drop(id: int) -> void:
	var root: Node3D = actors[id]
	var caster := root.get_node("Caster") as SpellCaster
	caster.stop_channel()
	caster.combatant.dead = true
	root.queue_free()
	actors.erase(id)

func _snapshot(player: Player) -> Dictionary:
	var c := GameSession.character
	var items := {}
	var path := SpellFactory.Kit.path_for(c)
	var flow: bool = not path.is_empty() and GameSession.own_flag(StringName("maestria_"+SpellFactory.Kit.slug(path)),false)
	for slot: StringName in CharacterState.EQUIP_SLOTS:
		var it: ItemInstance = c.equipment.get(slot)
		if it:
			items[slot] = it.to_dict()
	return {"finisher":bool(GameSession.own_flag(&"hecho_8",false)),"flow":flow,"items":items,"attr":c.attr.duplicate(),"talents":c.talents.duplicate(),"path":c.combat_path,
		"legacy":int(c.stats_log.get(&"legado",0)),"renown":int(c.stats_log.get(&"renombre",0)),
		"level":c.level,"role":c.hero_class,"mana":player.combatant.mana,"charge":player.caster.ult_charge}

func _decode(data: Dictionary) -> CharacterState:
	if not data.get("items") is Dictionary or not data.get("path") is String or not data.get("role") is String:
		return null
	if not data.get("level") is int or data.level < 1 or data.level > 100 or (data.role != "" and not SpellFactory.Kit.RESOURCES.has(data.role)):
		return null
	for key in ["mana","charge"]:
		if not data.get(key) is float or not is_finite(data[key]):
			return null
	for key in ["legacy","renown"]:
		if not data.get(key) is int or data[key]<0 or data[key]>1000000000:
			return null
	var c := CharacterState.new()
	c.level = data.level
	c.hero_class = data.role
	c.combat_path = data.path
	c.set_meta("coop_finisher",data.get("finisher")==true)
	c.set_meta("coop_mastery",data.get("flow")==true)
	c.stats_log[&"legado"] = data.legacy
	c.stats_log[&"renombre"] = data.renown
	for key in ["attr","talents"]:
		if not data.get(key) is Dictionary or data[key].size()>200:
			return null
		for stat: Variant in data[key]:
			if not (stat is StringName or stat is String) or not data[key][stat] is int or data[key][stat]<0 or data[key][stat]>1000:
				return null
			c.get(key)[StringName(stat)] = data[key][stat]
	for slot: Variant in data.items:
		if slot not in CharacterState.EQUIP_SLOTS or not data.items[slot] is Dictionary:
			return null
		var row: Dictionary = data.items[slot]
		for field in ["uid","base_id","rarity","legendary_id","enchant"]:
			if not row.get(field) is String or row[field].length()>128:
				return null
		for field in ["level","upgrade","durability","count","rerolls"]:
			if not row.get(field) is int or row[field]<0 or row[field]>10000:
				return null
		if not row.get("affixes") is Array or row.affixes.size()>24 or not Database.get_def(&"item",StringName(row.base_id)):
			return null
		for aff: Variant in row.affixes:
			if not aff is Dictionary or not aff.get("id") is String or typeof(aff.get("value")) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(aff.value) or absf(aff.value)>100000:
				return null
		c.equipment[StringName(slot)] = ItemInstance.from_dict(row)
	return c

func _kit(id: int,data: Dictionary) -> void:
	var c := _decode(data)
	if not c or c.hero_class != net.members[id].hero or c.level != net.members[id].level:
		return
	var stamp := hash([data.items,data.attr,data.talents,data.path,data.level,data.legacy,data.renown,data.get("finisher"),data.get("flow")])
	if sheets.has(id) and sheets[id][3] == stamp:
		return
	sheets[id] = [c,data.mana,data.charge,stamp]
	if actors.has(id):
		var caster := get_caster(id)
		var unit := caster.combatant
		unit.peer_character = c
		unit.level = c.level
		unit.rebuild_peer()
		for child in caster.get_children():
			if child is SetEffects:
				child.refresh()

func get_caster(id: int) -> SpellCaster:
	if not actors.has(id):
		return null
	return actors[id].get_node("Caster") as SpellCaster

func _spawn(id: int,pos: Vector3) -> void:
	var c: CharacterState = sheets[id][0]
	var root := CharacterBody3D.new()
	root.collision_layer = 0
	root.collision_mask = 0
	root.position = pos
	root.name = "Ally%d" % id
	root.process_mode = PROCESS_MODE_PAUSABLE
	var unit := Combatant.new()
	unit.name = "Combatant"
	unit.peer_id = id
	unit.peer_character = c
	unit.hero_class = c.hero_class
	unit.setup(CharacterStats.build(c),c.level,Combatant.Faction.PLAYER)
	root.add_child(unit)
	var hurt := Area3D.new()
	hurt.name = "DuelHurt"
	hurt.collision_layer = 0
	hurt.collision_mask = 0
	hurt.set_meta("combatant",unit)
	var hit_shape := CollisionShape3D.new()
	hit_shape.shape = CapsuleShape3D.new()
	hit_shape.shape.height = 1.8
	hit_shape.shape.radius = 0.4
	hit_shape.position.y = 0.9
	hurt.add_child(hit_shape)
	root.add_child(hurt)
	var caster := SpellCaster.new()
	caster.name = "Caster"
	root.add_child(caster)
	add_child(root)
	root.add_to_group(&"allies") # los enemigos también lo ven y lo atacan
	unit.mana = clampf(sheets[id][1],0,unit.max_mana())
	caster.ult_charge = clampf(sheets[id][2],0,1)
	actors[id] = root
	root.set_meta("aim_time",0)
	root.set_meta("last_charge",caster.ult_charge)

func _physics_process(delta: float) -> void:
	if not net.local_id:
		return
	if region != view.region:
		region = view.region
		previous = 0
		for id: int in actors.keys():
			_drop(id)
	elapsed += delta
	if elapsed < 0.08:
		return
	elapsed = 0
	if net.local_id != 1:
		var p := GameSession.player as Player
		if not p or not p.caster or not net.viewing or not view.expires or p.combatant.dead:
			_set_guest(null)
			previous = 0
			return
		_set_guest(p.combatant)
		resend += 0.08
		var snapshot := _snapshot(p)
		var stamp := hash([snapshot.items,snapshot.attr,snapshot.talents,snapshot.path,snapshot.flow,snapshot.finisher,snapshot.level,snapshot.legacy,snapshot.renown])
		if (stamp != previous or resend >= 5) and net.members[net.local_id].level == snapshot.level:
			net.equip(snapshot)
			previous = stamp
			resend = 0.0
		net.aim(p.aim_dir() if is_instance_valid(p.caster.channel) and not p.caster.channel.is_queued_for_deletion() else Vector3.ZERO)
		return
	for id: int in sheets:
		if not net.in_encounter(id,region):
			if actors.has(id):
				var old := get_caster(id)
				sheets[id][1] = old.combatant.mana
				sheets[id][2] = old.ult_charge
				_drop(id)
			continue
		var pose: Array = net.poses[id]
		if not actors.has(id):
			_spawn(id,pose[2])
		var root: Node3D = actors[id]
		root.global_position = pose[2]
		root.rotation.y = pose[3]
		(root.get_node("DuelHurt") as Area3D).collision_layer = (1<<4) if Coop.duel.fighting(id) else 0
		var caster := get_caster(id)
		var unit := caster.combatant
		if not Coop.duel.fighting(id):
			unit.health = maxf(1.0,pose[4]*unit.max_health())
		if Coop.rescue.deadlines.has(id):
			unit.set_meta("coop_downed",true)
		else:
			unit.remove_meta("coop_downed")
		if Time.get_ticks_msec()-int(root.get_meta("aim_time")) > 350 and is_instance_valid(caster.channel):
			caster.stop_channel()
		if not is_equal_approx(root.get_meta("last_charge"),caster.ult_charge):
			net.restore(id,0.0,0.0,caster.ult_charge)
			root.set_meta("last_charge",caster.ult_charge)

func _aim(id: int,dir: Vector3) -> void:
	var caster := get_caster(id)
	if caster and is_instance_valid(caster.channel):
		if dir == Vector3.ZERO:
			caster.stop_channel()
		else:
			actors[id].set_meta("aim_time",Time.get_ticks_msec())
			caster.set_aim(caster.combatant.world_position()+Vector3.UP*1.5,dir)

func _restore(hp: float,mp: float,charge: float) -> void:
	var p := GameSession.player as Player
	if not p or p.combatant.dead or not view.expires:
		return
	if hp > 0:
		p.combatant.heal(hp)
	if mp > 0:
		p.combatant.restore_mana(mp)
	if charge >= 0:
		p.caster.ult_charge = clampf(charge,0,1)
		p.caster.ultimate_charge_changed.emit(p.caster.ult_charge)

func _ultimate(c: Combatant,id: StringName,_origin: Vector3,dir: Vector3) -> void:
	if net.viewing and view.expires and c == GameSession.player_combatant():
		net.request_action("ult:"+String(id),dir)

func launch(id: int,key: String,dir: Vector3) -> bool:
	var caster := get_caster(id)
	if not caster or not net.in_encounter(id,region):
		return false
	var unit := caster.combatant
	var origin := unit.world_position()+Vector3.UP*1.5
	if key.begins_with("ult:"):
		caster.cast_ultimate(origin,dir,StringName(key.substr(4)))
		return true
	var token := key.get_slice("|",0)
	if not SpellFactory.Kit.allowed(unit.peer_character,StringName(token)):
		return false
	var parts := token.split(".")
	var spec := SpellFactory.build(parts[0],parts[1],parts[2],unit,unit.peer_character)
	var mult := key.get_slice("|",1).to_float()
	if not is_finite(mult):
		return false
	mult = clampf(mult,1.0,float(caster._overcharge().mult))
	spec.radius *= 1.0 + (mult-1.0)*0.5
	actors[id].set_meta("aim_time",Time.get_ticks_msec())
	return caster.cast(spec,origin,dir,mult)

func basic(id: int,raw: String) -> SpellSpec:
	var caster := get_caster(id)
	if not caster:
		return null
	var c := caster.combatant
	var item: ItemInstance = c.peer_character.equipment.get(&"arma_principal")
	var d := item.definition() if item else null
	var kind := raw.get_slice("|",0)
	var value := raw.get_slice("|",1).to_float()
	if not is_finite(value):
		return null
	var element := d.element if d and d.element in SpellFactory.ELEMENTS else &"fisico"
	var rate := clampf(d.weapon_speed,0.5,2) if d and d.weapon_speed>0 else 1.0
	var speed := maxf(0.3,c.stats.get_stat(&"vel_ataque")/100.0*rate)
	var s := SpellSpec.new()
	s.basic = true
	s.form = &"melee"
	s.physical = element == &"fisico"
	s.element = element
	s.range = 3.0
	s.color = Color.WHEAT
	s.set_meta("kind",kind)
	var power := c.stats.get_stat(&"dano_arma")
	match kind:
		"light":
			var row: Array = CombatController.LIGHT[clampi(int(value),0,2)]
			s.damage = power*float(row[3])
			s.cooldown = (row[0]+row[1]+row[2])/speed
		"heavy":
			s.damage = power*(CombatController.HEAVY[3]+0.8*clampf(value,0,1))
			s.cooldown = 0.6/speed
		"arrow":
			if not d or d.category != &"arco" or value<0.2 or value>1:
				return null
			s.form = &"proyectil"
			s.range = 40
			s.speed = lerpf(18,55,value)
			s.cooldown = 0.3
			s.damage = power*lerpf(0.35,1.2 if value>=0.999 else 1.0,value)
		"magic":
			var school := element if not s.physical else &"arcano"
			s = SpellFactory.build(school,&"proyectil",&"ninguno",c)
			var weapon := d.category if d else &""
			s.damage = DamageSheet.basic_spell(c.stats,s.damage,weapon)
			s.basic = true
			s.cost = 0
			s.cooldown = (0.35 if weapon == &"varita" else s.cooldown)/speed
			s.set_meta("kind",kind)
	return s

func weapon_hit(id: int,s: SpellSpec,origin: Vector3,point: Vector3) -> HitInfo:
	var caster := get_caster(id)
	if not caster:
		return null
	var unit := caster.combatant
	var kind: String = s.get_meta("kind","")
	if kind == "magic":
		return s.make_hit(unit)
	var h: HitInfo = HitInfo.make(unit,s.damage,s.element,[&"arma"])
	h.position = point
	h.direction = (point-origin).normalized()
	if kind != "arrow":
		var heavy := kind == "heavy"
		h.tags.append(&"melee")
		if heavy:
			h.tags.append(&"pesado")
		var item: ItemInstance = unit.peer_character.equipment.get(&"arma_principal")
		h.knockback = 7.0 if heavy else 3.0
		h.stagger = (item.definition().poise if item else 12.0)*(2.2 if heavy else 1.0)
	return h

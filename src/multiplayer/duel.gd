extends Node
## Solo una pareja puede dañarse. Un duelo no provoca muerte ni botín.
signal changed
var net
var coop
var pending := {}
var pair: Array[int] = []
var original := {}
var until := 0
var tick := 0.0
var ending := false
var result := ""
var zone := ""

func bind(channel: Node,owner_: Node) -> void:
	net = channel
	coop = owner_
	net.group_request.connect(_request)
	net.group_update.connect(_receive)
	net.changed.connect(_membership)

func id_of(c: Combatant) -> int:
	if not net or not is_instance_valid(c):
		return 0
	return net.local_id if c==GameSession.player_combatant() else c.peer_id

func fighting(id: int) -> bool:
	return id in pair

func rival(id: int) -> bool:
	return pair.size()==2 and net.local_id!=id and fighting(net.local_id) and fighting(id)

func concealed(id: int, pose: Array) -> bool:
	return rival(id) and pose.size()>8 and pose[8]

func allowed(a: Combatant,b: Combatant) -> bool:
	var x := id_of(a)
	var y := id_of(b)
	return x!=y and pair.size()==2 and x in pair and y in pair

func isolated(a: Combatant,b: Combatant) -> bool:
	if a==b:
		return false
	return (fighting(id_of(a)) or fighting(id_of(b))) and not allowed(a,b)

func unit(id: int) -> Combatant:
	if id==net.local_id:
		return GameSession.player_combatant()
	var caster: SpellCaster = coop.native.get_caster(id)
	return caster.combatant if caster else null

func request(target: int) -> void:
	if not GameSession.in_combat and not coop.rescue.blocked() and not coop.trade.locked():
		net.ask_group("duel","challenge",{"target":target})

func respond(accept: bool) -> void:
	net.ask_group("duel","accept" if accept else "decline",{})

func surrender() -> void:
	net.ask_group("duel","surrender",{})

func _near(a: int,b: int,radius := 15.0) -> bool:
	if not net.members.has(a) or not net.members.has(b) or not net.poses.has(a) or not net.poses.has(b):
		return false
	var p: Array = net.poses[a]
	var q: Array = net.poses[b]
	return p[1]!="" and p[1]==q[1] and p[1]==coop.zone and p[4]>0 and q[4]>0 and p[2].distance_to(q[2])<=radius and (a==1 or net.in_encounter(a,coop.zone)) and (b==1 or net.in_encounter(b,coop.zone))

func _request(sender: int,feature: String,action: String,data: Dictionary) -> void:
	if feature!="duel":
		return
	if action=="challenge":
		var target := int(data.get("target",0))
		if pair.size()>0 or not pending.is_empty() or sender==target or not _near(sender,target) or not unit(sender) or not unit(target):
			return
		result = ""
		pending = {"from":sender,"to":target}
		until = Time.get_ticks_msec()+20000
		_publish()
	elif action=="decline" and sender==int(pending.get("to",0)):
		pending.clear()
		_publish()
	elif action=="accept" and sender==int(pending.get("to",0)):
		var a: int = pending.from
		if not _near(a,sender) or coop.rescue.deadlines.has(a) or coop.rescue.deadlines.has(sender) or not coop.trade.desk.is_empty():
			pending.clear()
			_publish()
			return
		pair.assign([a,sender])
		zone = coop.zone
		original.clear()
		for id: int in pair:
			var c := unit(id)
			original[id] = [c.health,c.mana,c.shield]
			c.health = c.max_health()
			c.clear_statuses()
		pending.clear()
		until = Time.get_ticks_msec()+180000
		_publish()
	elif action=="surrender" and sender in pair:
		finish("Victoria de "+str(net.members[pair[1] if pair[0]==sender else pair[0]].name))

func _publish() -> void:
	for id: int in net.members:
		net.tell_group(id,"duel","state",{"pair":pair.duplicate(),"pending":pending.duplicate(),"result":result})

func intercept(a: Combatant,b: Combatant,amount: float) -> bool:
	if net.local_id==1 and allowed(a,b) and amount>=b.health:
		_finish_later.call_deferred(id_of(a))
		return true
	return false

func _finish_later(winner: int) -> void:
	if pair.size()==2:
		finish("Victoria de "+str(net.members.get(winner,{}).get("name","compañero")))

func finish(text: String) -> void:
	if pair.is_empty() or ending:
		return
	ending = true
	for id: int in pair:
		var c := unit(id)
		if c:
			c.clear_statuses()
			c.health = clampf(original[id][0],1,c.max_health())
			c.mana = clampf(original[id][1],0,c.max_mana())
			c.shield = original[id][2]
			if id==1:
				c.health_changed.emit(c.health,c.max_health())
				c.resources_changed.emit()
			else:
				net.tell_group(id,"duel","vitals",{"health":c.health,"mana":c.mana,"shield":c.shield})
	pair.clear()
	original.clear()
	result = text
	ending = false
	_publish()

func _membership() -> void:
	if net.local_id==1:
		if pair.any(func(id): return not net.members.has(id)):
			finish("Duelo finalizado por desconexión.")
		if not pending.is_empty() and (not net.members.has(pending.from) or not net.members.has(pending.to)):
			pending.clear()
			_publish()
	elif net.local_id==0:
		pair.clear()
		pending.clear()
		changed.emit()

func _process(delta: float) -> void:
	if net.local_id!=1:
		return
	if not pending.is_empty() and Time.get_ticks_msec()>until:
		pending.clear()
		_publish()
	if pair.is_empty():
		return
	if coop.zone!=zone or not _near(pair[0],pair[1],40.0) or Time.get_ticks_msec()>until:
		finish("Duelo finalizado por distancia o tiempo.")
		return
	tick += delta
	if tick<0.1:
		return
	tick = 0
	for id: int in pair:
		var c := unit(id)
		if c and id!=1:
			net.tell_group(id,"duel","vitals",{"health":c.health,"mana":c.mana,"shield":c.shield})

func _receive(feature: String,action: String,data: Dictionary) -> void:
	if feature!="duel":
		return
	if action=="state":
		pair.assign(data.get("pair",[]))
		pending = data.get("pending",{})
		result = str(data.get("result",""))
		if result!="":
			EventBus.toast.emit(result,&"info")
		changed.emit()
	elif action=="vitals":
		var c := GameSession.player_combatant()
		if c and not c.dead:
			c.health = clampf(float(data.get("health",c.health)),1,c.max_health())
			c.mana = clampf(float(data.get("mana",c.mana)),0,c.max_mana())
			c.shield = maxf(0,float(data.get("shield",0)))
			c.health_changed.emit(c.health,c.max_health())
			c.resources_changed.emit()

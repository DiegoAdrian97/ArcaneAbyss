extends Node
## Derribo previo a la muerte. El anfitrión verifica distancia, daño y duración.
signal changed
const BLEED := 30.0
const REVIVE := 5.0
const DISTANCE := 3.0
var net
var coop
var down := false
var assisting := false
var states := {}
var attempts := {}
var deadlines := {}
var local_until := 0
var last_frame := 0
var tick := 0.0
var finishing := false
var zone := ""

func bind(channel: Node, owner_: Node) -> void:
	net = channel
	coop = owner_
	process_mode = PROCESS_MODE_ALWAYS
	net.group_request.connect(_request)
	net.group_update.connect(_update)
	EventBus.actor_damaged.connect(_damaged)
	net.changed.connect(_membership)

func _membership() -> void:
	if not net.local_id:
		if down:
			_die()
		assisting = false
		states.clear()
		attempts.clear()
		deadlines.clear()
		changed.emit()
	elif net.local_id == 1:
		for id: int in deadlines.keys():
			if not net.members.has(id):
				deadlines.erase(id)
		for id: int in attempts.keys():
			if not net.members.has(id):
				attempts.erase(id)

func participating() -> bool:
	return net.local_id != 0 and not coop.zone.is_empty() and (net.local_id == 1 or (net.viewing and coop.shared.expires > 0))

func blocked() -> bool:
	return down or assisting

func intercept(c: Combatant, amount: float) -> bool:
	if finishing or c != GameSession.player_combatant() or not participating() or amount < c.health or c.dead:
		return false
	var other := false
	for id: int in net.members:
		if id != net.local_id and net.poses.has(id) and net.poses[id][1] == coop.zone and net.poses[id][2].distance_to(c.world_position()) < net.REACH:
			other = true
	if not other:
		return false
	down = true
	c.set_meta("coop_downed",true)
	local_until = Time.get_ticks_msec()+int(BLEED*1000)
	last_frame = Time.get_ticks_msec()
	var p := GameSession.player as Player
	if p:
		p.combat.cancel()
		p.caster.stop_channel()
		p.riding.step_off()
		if p.riding.active():
			p.riding.dismount(true,true)
	net.ask_group("rescue","down",{})
	EventBus.toast.emit("Caíste. Un compañero puede reanimarte desde Cooperativo.",&"info")
	changed.emit()
	return true

func start_revive(target: int) -> void:
	if participating() and not down:
		net.ask_group("rescue","revive",{"target":target})

func _pose(id: int) -> Array:
	if id == 1 and is_instance_valid(GameSession.player):
		var c := GameSession.player_combatant()
		return [coop.zone,GameSession.player.global_position,c.health,c.last_hurt]
	if not net.poses.has(id) or Time.get_ticks_msec()-int(net.pose_time.get(id,0)) > 1500:
		return []
	var p: Array = net.poses[id]
	return [p[1],p[2],p[4],0.0]

func _request(id: int,feature: String, action: String,data: Dictionary) -> void:
	if feature != "rescue":
		return
	var p := _pose(id)
	if p.is_empty() or p[0] != coop.zone or (id != 1 and not net.viewers.has(id)):
		return
	if action == "down":
		if not deadlines.has(id):
			deadlines[id] = Time.get_ticks_msec()+int(BLEED*1000)
		attempts.erase(id)
	elif action == "revive":
		var target := int(data.get("target",0))
		var t := _pose(target)
		if deadlines.has(id) or not deadlines.has(target) or t.is_empty() or p[0]!=t[0] or p[1].distance_to(t[1]) > DISTANCE:
			return
		for helper: int in attempts:
			if attempts[helper].target == target:
				return
		attempts[id] = {"target":target,"until":Time.get_ticks_msec()+int(REVIVE*1000),"origin":p[1],"hurt":p[3]}
		net.tell_group(id,"rescue","channel",{})
	elif action == "hurt":
		attempts.erase(id)

func _damaged(c: Combatant,_hit: HitInfo,r: HitResult) -> void:
	if r.final>0 and c==GameSession.player_combatant() and assisting:
		assisting = false
		net.ask_group("rescue","hurt",{})

func _process(delta: float) -> void:
	if not net.local_id:
		return
	if down and (Time.get_ticks_msec()-last_frame>2500 or coop.zone!=zone and zone!=""):
		_die()
	tick += delta
	if tick<0.1:
		return
	tick = 0
	if net.local_id != 1:
		return
	var now := Time.get_ticks_msec()
	for id: int in attempts.keys():
		var a: Dictionary = attempts[id]
		var p := _pose(id)
		var t := _pose(a.target)
		if p.is_empty() or t.is_empty() or p[0]!=t[0] or p[1].distance_to(a.origin)>0.5 or p[1].distance_to(t[1])>DISTANCE or deadlines.has(id) or not deadlines.has(a.target) or p[3]!=a.hurt:
			attempts.erase(id)
			net.tell_group(id,"rescue","cancel",{})
		elif now>=a.until:
			deadlines.erase(a.target)
			attempts.erase(id)
			net.tell_group(id,"rescue","cancel",{})
			net.tell_group(a.target,"rescue","revived",{})
	for id: int in deadlines.keys():
		if now>=deadlines[id]:
			deadlines.erase(id)
			net.tell_group(id,"rescue","dead",{})
	var roster := {}
	var all_down := true
	var count := 0
	for id: int in net.members:
		var p := _pose(id)
		if p.is_empty() or p[0]!=coop.zone or (id!=1 and not net.viewers.has(id)):
			continue
		count += 1
		if p[2]>0 and not deadlines.has(id):
			all_down = false
		roster[id] = maxf(0,float(deadlines.get(id,now)-now)/1000.0)
	if count>1 and all_down and not deadlines.is_empty():
		for id: int in deadlines.keys():
			net.tell_group(id,"rescue","dead",{"wipe":true})
		deadlines.clear()
		attempts.clear()
	for id: int in net.members:
		net.tell_group(id,"rescue","state",{"players":roster,"zone":coop.zone})

func _update(feature: String,action: String,data: Dictionary) -> void:
	if feature!="rescue":
		return
	match action:
		"state":
			var before := {}
			for id: int in states:
				before[id] = float(states[id])>0
			var old_zone := zone
			states = data.get("players",{})
			zone = str(data.get("zone",""))
			last_frame = Time.get_ticks_msec()
			if down and states.has(net.local_id):
				local_until = last_frame+int(float(states[net.local_id])*1000)
			var after := {}
			for id: int in states:
				after[id] = float(states[id])>0
			if before==after and old_zone==zone:
				return
		"channel":
			assisting = true
			UiManager.close_all()
		"cancel": assisting = false
		"revived":
			down = false
			assisting = false
			var c := GameSession.player_combatant()
			if c and not c.dead:
				c.remove_meta("coop_downed")
				c.health = c.max_health()*0.35
				c.dodge_time = 2.0
				c.health_changed.emit(c.health,c.max_health())
			EventBus.toast.emit("Volvés al combate con 35 % de vida.",&"info")
		"dead":
			if data.get("wipe",false):
				EventBus.toast.emit("El grupo cayó. Regresen al santuario para intentarlo de nuevo.",&"mal")
			_die()
	changed.emit()

func _die() -> void:
	if not down:
		return
	down = false
	assisting = false
	var c := GameSession.player_combatant()
	if not c or c.dead:
		return
	finishing = true
	c.remove_meta("coop_downed")
	c.health = 0
	c.dead = true
	var h := HitInfo.make(null,0,&"fisico",[&"coop_derrota"])
	c.died.emit(h)
	EventBus.actor_died.emit(c,h)
	EventBus.player_died.emit()
	finishing = false
	changed.emit()

func caption() -> String:
	if down:
		return "Derribado · %.0f s · Esperá a un compañero" % maxf(0,float(local_until-Time.get_ticks_msec())/1000)
	if assisting:
		return "Reanimando · quedate cerca y evitá recibir daño"
	return ""

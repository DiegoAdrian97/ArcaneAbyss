extends Node3D
## Una sola rutina por NPC. El anfitrión envía cuerpo, apariencia y tiempo del clip.
var vitals := {}
var net
var coop
var saved := {}
var spawned := {}
var received := {}
var expires := 0
var elapsed := 0.0
var zone := ""

func bind(channel: Node, owner_: Node) -> void:
	net = channel
	coop = owner_
	net.group_update.connect(_receive)
	net.changed.connect(_session)

func following() -> bool:
	return net and net.local_id>1 and net.viewing and coop.shared.expires>0 and expires>Time.get_ticks_msec() and zone==coop.zone

func _session() -> void:
	if not net.viewing or not net.local_id:
		clear()

func key(n: Npc) -> String:
	return str(n.get_meta("shared_npc_key","%s@%.2f,%.2f,%.2f" % [n.npc_id,n._home.origin.x,n._home.origin.y,n._home.origin.z]))

func _process(delta: float) -> void:
	if not net or not net.local_id:
		return
	if zone!=coop.zone:
		clear()
		zone = coop.zone
	elapsed += delta
	if net.local_id==1:
		if elapsed>=0.1:
			elapsed = 0
			_publish()
		return
	if not following():
		if not saved.is_empty():
			clear()
		return
	for code: String in received:
		var n: Npc = _find(code)
		if not n:
			continue
		var d: Dictionary = received[code]
		var target: Transform3D = d.transform
		n.global_transform = n.global_transform.interpolate_with(target,1-exp(-22*delta)) if n.global_position.distance_to(target.origin)<5 else target
		n.model.transform = d.model
		n.talk_area.position = d.talk
		var body := n.get_node_or_null("Cuerpo") as Node3D
		if body:
			body.position = d.talk+Vector3.UP*0.875
		if n.anim and n.anim.has_animation(d.clip):
			if n.anim.current_animation!=d.clip:
				n.anim.play(d.clip,0.1)
			if absf(n.anim.current_animation_position-float(d.time))>0.18:
				n.anim.seek(d.time,true)

func _publish() -> void:
	if coop.zone.is_empty() or not GameSession.player:
		return
	var rows := []
	vitals.clear()
	for id: int in net.members:
		var c: Combatant = coop.duel.unit(id)
		if c:
			vitals[id] = [c.health/maxf(1,c.max_health()),c.mana/maxf(1,c.max_mana())]
	for node in get_tree().get_nodes_in_group(&"npcs"):
		var n := node as Npc
		if not n or not n.is_visible_in_tree() or n.global_position.distance_to(GameSession.player.global_position)>150:
			continue
		rows.append({"key":key(n),"id":String(n.npc_id),"transform":n.global_transform,"model":n.model.transform,"talk":n.talk_area.position,"clip":String(n.anim.current_animation) if n.anim else "","time":n.anim.current_animation_position if n.anim else 0.0,"look":n.face.look if n.face else {},"marker":String(n.marker_kind),"working":n._tool!=null and n._tool.visible,"routine":String(n.routine_anim)})
		if rows.size()>=80:
			break
	for id: int in net.viewers:
		if net.in_encounter(id,coop.zone):
			net.tell_group(id,"scene","npcs",{"zone":coop.zone,"rows":rows,"center":GameSession.player.global_position,"vitals":vitals})

func _find(code: String) -> Npc:
	if spawned.has(code):
		return spawned[code] if is_instance_valid(spawned[code]) else null
	for node in get_tree().get_nodes_in_group(&"npcs"):
		if node is Npc and key(node)==code:
			return node
	return null

func _receive(feature: String,action: String,data: Dictionary) -> void:
	if feature!="scene" or action!="npcs" or net.local_id<=1 or not net.viewing or data.get("zone","")!=coop.zone or not data.get("rows") is Array:
		return
	vitals = data.get("vitals",{})
	var next := {}
	for d: Variant in data.rows:
		if not d is Dictionary or not d.get("key") is String or not d.get("id") is String or not d.get("transform") is Transform3D or not d.get("model") is Transform3D or not d.get("talk") is Vector3 or not d.get("clip") is String or not d.get("time") is float or not d.get("look") is Dictionary:
			return
		if not d.transform.is_finite() or not d.model.is_finite() or not d.talk.is_finite() or not is_finite(d.time) or not Database.get_def(&"npc",StringName(d.id)):
			return
		next[d.key] = d
	expires = Time.get_ticks_msec()+1500
	received = next
	var center: Vector3 = data.center
	for node in get_tree().get_nodes_in_group(&"npcs"):
		var n := node as Npc
		if not n or n.global_position.distance_to(center)>150:
			continue
		var code := key(n)
		if not saved.has(n.get_instance_id()) and not spawned.has(code):
			saved[n.get_instance_id()] = [n,n.global_transform,n.model.transform,n.visible,n.is_physics_processing(),n.talk_area.enabled,n.talk_area.position,n.collision_layer,n.talk_area.collision_layer,n.face.look.duplicate(true) if n.face else {}]
		n.set_meta("coop_remote",true)
		n.set_physics_process(false)
		n.set_meta("coop_shadow",not next.has(code))
		n.visible = next.has(code)
		n.talk_area.enabled = next.has(code)
		n.collision_layer = 1 if next.has(code) else 0
		n.talk_area.collision_layer = (1<<5) if next.has(code) else 0
	for code: String in next:
		var d: Dictionary = next[code]
		var n := _find(code)
		if not n:
			n = Npc.new()
			n.npc_id = StringName(d.id)
			n.set_meta("shared_npc_key",code)
			n.set_meta("coop_remote",true)
			add_child(n)
			n.set_physics_process(false)
			spawned[code] = n
		n.visible = true
		n.set_meta("coop_shadow",false)
		n.marker_kind = StringName(d.get("marker",""))
		n.routine_anim = StringName(d.get("routine","idle"))
		if d.get("working",false):
			n.play(&"work")
		elif n._tool:
			n._tool.visible = false
		if n.face and not d.look.is_empty() and n.face.look!=d.look:
			n.face.wear(d.look)
	for code: String in spawned.keys():
		if not next.has(code):
			spawned[code].queue_free()
			spawned.erase(code)
	QuestPlaces.forget()

func clear() -> void:
	for state: Array in saved.values():
		# Al cambiar de zona la anterior ya salió del mundo y espera a borrarse: no hay rutina que devolverle.
		if is_instance_valid(state[0]) and (state[0] as Npc).is_inside_tree():
			var n: Npc = state[0]
			n.remove_meta("coop_remote")
			n.remove_meta("coop_shadow")
			n.global_transform = state[1]
			n.model.transform = state[2]
			n.visible = state[3]
			n.set_physics_process(state[4])
			n.talk_area.enabled = state[5]
			n.talk_area.position = state[6]
			n.collision_layer = state[7]
			n.talk_area.collision_layer = state[8]
			if n.face and not state[9].is_empty():
				n.face.wear(state[9])
			var shape := n.get_node_or_null("Cuerpo") as Node3D
			if shape:
				shape.position = state[6]+Vector3.UP*0.875
			n.apply_routine(GameSession.world.hour)
			n.update_marker()
	saved.clear()
	for n in spawned.values():
		if is_instance_valid(n):
			n.queue_free()
	spawned.clear()
	received.clear()
	expires = 0
	QuestPlaces.forget()

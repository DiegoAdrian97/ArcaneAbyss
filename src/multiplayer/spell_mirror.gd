extends Node3D
## Solo presentación. Nunca crea SpellProjectile, SpellArea ni Ultimate en el receptor.
const Look := preload("res://src/magic/ultimates/ultimate_look.gd")
const FIELDS := ["key","role","path","technique","effect","element","form","modifier","color","tier","mastery","physical","radius","duration","basic","combo","catalyst","stealth","count","speed","damage","range"]
var net
var view
var moving := {}
var stamp := 0.0

func bind(channel: Node, shared: Node) -> void:
	net = channel
	view = shared
	EventBus.coop_visual.connect(_send)
	net.stage_received.connect(_show)

func _send(s: SpellSpec,kind: String,a: Vector3,b: Vector3,size: float) -> void:
	if net.local_id != 1 or net.viewers.is_empty() or view.region.is_empty():
		return
	var owner_id := int(s.get_meta("source_peer",0))
	if not owner_id or s.basic or (kind == "beam" and Time.get_ticks_msec()-int(s.get_meta("last_net_beam",-100)) < 45):
		return
	if kind == "beam":
		s.set_meta("last_net_beam",Time.get_ticks_msec())
	var data := []
	for field: String in FIELDS:
		data.append(s.get(field))
	net.presentation(owner_id,view.region,[view.region,kind,data,a,b,size,s.get_meta("ultimate_role",""),s.get_instance_id()],kind in ["flight","beam","area_loop"])

func _process(delta: float) -> void:
	if net.local_id == 1 and not net.viewers.is_empty():
		stamp += delta
		if stamp < 0.05:
			return
		stamp = 0
		for node in get_tree().get_nodes_in_group(&"spell_projectiles"):
			var p := node as SpellProjectile
			if p and p.spec and p.spec.has_meta("source_peer"):
				_send(p.spec,"flight",p.global_position,p.velocity,float(p.get_instance_id()))
		for node in get_tree().get_nodes_in_group(&"spell_areas"):
			var area := node as SpellArea
			if area and area.spec and area.spec.has_meta("source_peer"):
				_send(area.spec,"area_loop",area.global_position,Vector3.ZERO,float(area.get_instance_id()))
	for id: String in moving.keys():
		var state: Dictionary = moving[id]
		var node: Node3D = state.node
		state.life -= delta
		if not is_instance_valid(node) or state.life <= 0 or not net.viewing or not view.expires:
			if is_instance_valid(node):
				node.queue_free()
			moving.erase(id)
		elif state.type == "flight":
			node.global_position = node.global_position.lerp(state.pos,1-exp(-36*delta))

func _show(packet: Array) -> void:
	if packet.size()!=8 or packet[0]!=view.region or not view.expires or not packet[2] is Array or packet[2].size()!=FIELDS.size():
		return
	var s := SpellSpec.new()
	for i in FIELDS.size():
		if typeof(packet[2][i]) != typeof(s.get(FIELDS[i])):
			return
		s.set(FIELDS[i],packet[2][i])
	s.valid = true
	var a: Vector3 = packet[3]
	var b: Vector3 = packet[4]
	var size: float = packet[5]
	var role: String = packet[6]
	if not a.is_finite() or not b.is_finite() or not is_finite(size):
		return
	match packet[1]:
		"ultimate": Look.activar(role,s.color,a)
		"wave": Look.onda(role,s.color,a,size)
		"burst": Look.descarga(role,s.color,a)
		"salida":
			SpellVfx.Art.play(s,a+b*0.94,b,"cast",0.36 if s.physical else 0.24)
			SpellVfx.salida(s,a,b)
		"healing":
			if not Firma.impacto(s,a,b):
				SpellVfx.heal_burst(a)
		"impact": SpellVfx.impact(s,a,b)
		"explosion": SpellVfx.explosion(s,a,size)
		"ray": SpellVfx.ray(s,a,b)
		"chain_arc": SpellVfx.chain_arc(s,a,b)
		"drain": SpellVfx.drain(s,a,b)
		"pulse": SpellVfx.pulse(s,a,size)
		"flight","area_loop","beam":
			var kind: String = packet[1]
			var id := "%s_%d_%d" % [kind,packet[7],int(size)]
			if not moving.has(id):
				if moving.size() >= 96:
					return
				var obj: Node3D
				match kind:
					"flight": obj = SpellVfx.projectile(s)
					"beam": obj = SpellVfx.beam(s)
					_: obj = SpellVfx.area(s)
				if not obj:
					return
				add_child(obj)
				obj.global_position = a
				moving[id] = {"node":obj,"type":kind,"life":0.0,"pos":a}
			var state: Dictionary = moving[id]
			state.life = 0.24
			state.pos = a
			if is_instance_valid(state.node):
				if kind == "beam":
					SpellVfx.beam_update(state.node,a,b)
				elif kind == "flight" and not b.is_zero_approx():
					state.node.basis = Basis.looking_at(b.normalized(),Vector3.RIGHT if absf(b.normalized().y)>0.98 else Vector3.UP)

extends Node

const Party = preload("res://src/multiplayer/party.gd")
const MountMirror := preload("res://src/multiplayer/mount_mirror.gd")
var net := Party.new()
var link := preload("res://src/multiplayer/link.gd").new()
var shared := preload("res://src/multiplayer/world_view.gd").new()
var battle := preload("res://src/multiplayer/combat.gd").new()
var native := preload("res://src/multiplayer/native_spells.gd").new()
var rescue := preload("res://src/multiplayer/rescue.gd").new()
var trade := preload("res://src/multiplayer/trade.gd").new()
var scene: Node = preload("res://src/multiplayer/shared_npcs.gd").new()
var story: Node = preload("res://src/multiplayer/shared_story.gd").new()
var duel: Node = preload("res://src/multiplayer/duel.gd").new()
var scaling: Node = preload("res://src/multiplayer/enemy_scaling.gd").new()
var trip := preload("res://src/multiplayer/trip.gd").new()
var actors := {}
var marks := {}
var history := PackedStringArray()
var hud := Label.new()
var self_plate: Node3D
var party_hud := preload("res://src/ui/party_hud.gd").new()
var elapsed := 0.0
var zone := ""
var slot := -1
var refresh := 0.0
const SLOTS := [&"cabeza",&"torso",&"manos",&"piernas",&"botas",&"arma_principal",&"arma_secundaria"]

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	net.name = "Party"
	add_child(net)
	link.name = "Link"
	add_child(link)
	link.bind(net)
	net.far = link.is_far
	net.notice.connect(func(line: String) -> void: EventBus.toast.emit(line, &"info"))
	add_child(shared)
	shared.bind(net)
	add_child(battle)
	battle.bind(net,shared)
	add_child(native)
	native.bind(net,shared)
	battle.native = native
	add_child(trip)
	trip.bind(net,self)
	add_child(rescue)
	rescue.bind(net,self)
	add_child(trade)
	trade.bind(net,self)
	add_child(scene)
	scene.bind(net,self)
	add_child(story)
	story.bind(net,self)
	add_child(duel)
	duel.bind(net,self)
	add_child(scaling)
	scaling.bind(net)
	net.changed.connect(_changed)
	net.message.connect(_message)
	net.marker.connect(_mark)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	layer.add_child(party_hud)
	party_hud.bind(self)
	hud.position = Vector2(32,170)
	hud.add_theme_font_size_override("font_size",20)
	hud.add_theme_constant_override("outline_size",6)
	hud.add_theme_color_override("font_outline_color",Color.BLACK)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE

## Avisos, disparos y rayos de los enemigos del anfitrión, para que el invitado los vea venir.
func show(kind: String, data: Array) -> void:
	if net.local_id == 1 and not net.viewers.is_empty():
		net.show(kind, zone, data)

## Dónde se comparte el combate: la tierra abierta es una sola; cada expedición, la suya.
func _place() -> String:
	if Expedition.active():
		var e := GameSession.world.expedition
		return "exp:%d:%d" % [int(e.get(&"seed", 0)), int(e.get(&"depth", 1))]
	return "mundo" if is_instance_valid(World.current) and World.current.continent else String(GameSession.world.region)

## Distancia desde `at` hasta quien pelee más cerca: `own` es la del jugador de esta PC; el anfitrión cuenta también a sus invitados.
func nearest(at: Vector3, own: float) -> float:
	for id: int in net.viewers:
		if net.in_encounter(id, zone):
			own = minf(own, at.distance_to(net.poses[id][2]))
	return own

func create(password: String, seats: int) -> void:
	slot = GameSession.slot
	link.host(_profile(), password, seats)

func enter(where: String, password: String) -> void:
	slot = GameSession.slot
	link.join(_profile(), where, password)

func _profile() -> Dictionary:
	var c := GameSession.character
	var gear := []
	for key: StringName in SLOTS:
		var item: ItemInstance = c.equipment.get(key)
		if item and String(item.base_id).is_valid_identifier():
			gear.append([String(key),String(item.base_id),String(item.rarity)])
	var look := {}
	for key: Variant in c.look:
		if c.look[key] is String or c.look[key] is StringName:
			look[String(key)] = String(c.look[key])
	return {"gear":gear,"look":look,"name":String(c.name).strip_escapes().left(32),"level":c.level,"hero":String(c.hero_class)}

func _dress(body: PlayerBody, gear: Array) -> void:
	var equipment := {}
	for row: Array in gear:
		if row[0] not in SLOTS or not InventoryService.RARITY_ORDER.has(row[2]):
			continue
		var d := Database.get_def(&"item",StringName(row[1])) as ItemDefinition
		if not d or (d.slot != row[0] and not (row[0] == "arma_secundaria" and d.slot == &"arma_principal")):
			continue
		var item := ItemInstance.new()
		item.base_id = StringName(row[1])
		item.rarity = StringName(row[2])
		equipment[StringName(row[0])] = item
	body.show_weapons(true)
	body.dress(equipment)
	body.set_meta("gear",gear)

func _changed() -> void:
	if not net.peer:
		history.clear()
		hud.text = ""
	for id: int in actors.keys():
		if not net.members.has(id):
			_remove(actors,id)
		elif actors[id].get_meta("gear") != net.members[id].gear:
			_dress(actors[id],net.members[id].gear)
	for id: int in marks.keys():
		if not net.members.has(id):
			_remove(marks,id)

func _message(id: int, line: String) -> void:
	var text := "%s · %s" % [net.members[id].name,line]
	history.append(text)
	if history.size() > 12:
		history.remove_at(0)
	EventBus.toast.emit(text, &"info")

func _remove(bucket: Dictionary,id: int) -> void:
	if is_instance_valid(bucket.get(id)):
		bucket[id].queue_free()
	bucket.erase(id)

func _label(parent: Node,caption: String) -> Label3D:
	var tag := Label3D.new()
	tag.text = caption
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate = Color("7ce8db")
	tag.position.y = 2.25
	tag.visibility_range_end = 65.0
	parent.add_child(tag)
	return tag

func _mark(id: int, point: Vector3, region: String) -> void:
	if region != zone or zone.is_empty() or not net.members.has(id):
		return
	_remove(marks,id)
	var tag := _label(self,"◆ " + String(net.members[id].name))
	marks[id] = tag
	tag.global_position = point + Vector3.UP * 3
	tag.visibility_range_end = 500
	tag.fixed_size = true
	tag.pixel_size = 0.001
	await get_tree().create_timer(12).timeout
	if is_instance_valid(tag) and marks.get(id) == tag:
		_remove(marks,id)

# El cuerpo visual se interpola y puede estar oculto o montado. La cápsula
# sigue la posición física del rival en ambas máquinas, incluso entre invitados.
var duel_body: StaticBody3D

func _physics_process(_delta: float) -> void:
	if net.local_id and not zone.is_empty() and is_instance_valid(GameSession.player):
		for id: int in duel.pair:
			if not duel.rival(id) or not net.poses.has(id):
				continue
			var pose: Array = net.poses[id]
			if pose[1]!=zone or pose[4]<=0:
				continue
			if not duel_body:
				duel_body = StaticBody3D.new()
				duel_body.collision_mask = 0
				duel_body.collision_layer = 0
				var shape := CollisionShape3D.new()
				var capsule := CapsuleShape3D.new()
				capsule.radius = 0.35
				capsule.height = 1.8
				shape.shape = capsule
				shape.position.y = 0.9
				duel_body.add_child(shape)
				add_child(duel_body)
			duel_body.global_position = pose[2]
			duel_body.set_collision_layer_value(Player.DUEL_LAYER,true)
			return
	if duel_body:
		duel_body.collision_layer = 0

func _process(delta: float) -> void:
	if not net.peer and not link.busy:
		if trip.helping() and get_tree().current_scene and get_tree().current_scene.scene_file_path == SceneRouter.WORLD:
			trip.home()
		return
	if slot != GameSession.slot or not GameSession.character or (get_tree().current_scene and get_tree().current_scene.scene_file_path == SceneRouter.MENU):
		link.leave()
		return
	if not net.local_id:
		return
	var player := GameSession.player as Player
	var region := ""
	if is_instance_valid(player) and player.is_inside_tree() and not SceneRouter.busy:
		region = _place()
	if region != zone:
		zone = region
		for id: int in actors.keys():
			_remove(actors,id)
		for id: int in marks.keys():
			_remove(marks,id)
	if player and player.body:
		if not is_instance_valid(self_plate):
			self_plate = preload("res://src/ui/party_plate.gd").new()
			player.body.add_child(self_plate)
		self_plate.visible = duel.fighting(net.local_id) and not player.body.first_person
		if self_plate.visible:
			self_plate.update_info(GameSession.character.name,player.health_ratio(),true)
	shared.tick(zone,player,delta)
	refresh += delta
	if refresh > 1.0:
		refresh = 0
		net.update_profile(_profile())
	elapsed += delta
	if elapsed >= 0.05:
		elapsed = 0
		if zone.is_empty():
			net.send_pose("",Vector3.ZERO,0.0,0.0,0)
		else:
			var speed := player.velocity.length()
			var motion := 3 if not player.is_on_floor() else (2 if speed > 2.3 else (1 if speed > 0.2 else 0))
			var hp := clampf(player.combatant.health / maxf(1,player.combatant.max_health()),0,1)
			net.send_pose(zone,player.global_position,player.body.global_rotation.y,hp,motion,player.body.sheathed,MountMirror.state(player),VeloSigilo.activo(player.combatant))
		_update_hud(player)
	for id: int in net.poses:
		if id == net.local_id:
			continue
		var packet: Array = net.poses[id]
		if zone.is_empty() or packet[1] != zone or packet[4] <= 0:
			_remove(actors,id)
			continue
		var body: PlayerBody = actors.get(id)
		var target: Vector3 = packet[2]
		if not body:
			body = PlayerBody.new()
			add_child(body)
			body.manual_animation() # los gestos se suman después de avanzar el clip
			body.set_look(net.members[id].get("look",{})) # la cara y el pelo que eligió al crearse
			_dress(body,net.members[id].gear)
			var plate := preload("res://src/ui/party_plate.gd").new()
			body.add_child(plate)
			body.set_meta("party_plate",plate)
			actors[id] = body
			body.global_position = target
			body.rotation.y = packet[3]
		# Ocultar también el equipo y la placa. La colisión es independiente.
		body.visible = not duel.concealed(id,packet)
		body.sheathed = packet.size()>6 and packet[6]
		var mounted := MountMirror.show(body,packet[7] if packet.size()>7 else [],delta)
		var weight := 1.0 - exp(-18.0 * delta)
		var mount: MountLook
		if net.rides.has(id): # va de acompañante: se sienta en el animal del dueño
			var driver: int = net.rides[id]
			mount = player.riding.look if driver == net.local_id else Riding.look_of(driver)
		if is_instance_valid(mount):
			Riding.sit_behind(body,mount)
			body.advance(delta)
		elif not mounted:
			body.global_position = target if body.global_position.distance_to(target) > 6 else body.global_position.lerp(target,weight)
			body.rotation.y = lerp_angle(body.rotation.y,packet[3],weight)
			body.play([&"idle",&"walk",&"run",&"jump"][packet[5]])
			body.advance(delta)
		if body.has_meta("party_plate"):
			body.get_meta("party_plate").update_info(net.members[id].name,packet[4],duel.fighting(id))

## Los compañeros que están en el mismo lugar, para el radar y el mapa: {pos, yaw, name}.
func teammates() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not net.local_id or zone.is_empty():
		return out
	for id: int in net.poses:
		if id == net.local_id or not net.members.has(id):
			continue
		var pose: Array = net.poses[id]
		if pose[1] == zone and not duel.concealed(id, pose):
			out.append({"peer": id, "pos": pose[2], "yaw": pose[3], "name": net.members[id].name})
	return out

func _update_hud(player: Player) -> void:
	hud.visible = not UiManager.is_open() and not zone.is_empty()
	var rows := PackedStringArray()
	for id: int in net.members:
		if id == net.local_id:
			continue
		var d: Dictionary = net.members[id]
		var p: Array = net.poses.get(id,[])
		var where := "En tránsito"
		if p and p[1] != "":
			where = "%d m" % player.global_position.distance_to(p[2]) if zone == p[1] else ("En una mazmorra" if String(p[1]).begins_with("exp") else "Lejos")
			where += " · %d%% vida" % roundi(p[4]*100)
		rows.append("%s · Nv. %d · %s\n%s" % [d.name,d.level,d.hero,where])
	if net.viewing:
		rows.insert(0, "Peleando juntos" if shared.expires else "Lejos del anfitrión · Esc → Cooperativo → Ir con el anfitrión")
	if net.local_id > 1 and String(net.tale.get("mision", "")) != "":
		rows.append("Misión de %s · %s\n%s" % [net.members[1].name, net.tale.mision, preload("res://src/ui/misiones.gd")._keys(str(net.tale.get("paso", "")))])
	if rescue.caption() != "":
		rows.insert(0,rescue.caption())
	hud.text = rescue.caption()
	hud.position.y = 150+party_hud.cards.size()*91

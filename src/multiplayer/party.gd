extends Node
## Canal aislado de presencia. Nunca recibe recursos, partidas ni objetos de inventario.
signal changed
signal message(id: int, line: String)
signal marker(id: int, point: Vector3, zone: String)

const VERSION := "0.13.1-combat-4"
const PORT := 27481
var members := {}
var poses := {}
var status := "Sin conexión"
var peer: ENetMultiplayerPeer
var local_id := 0
var profile := {}
var deadline := 0
var pending := {}
var rates := {}
var serial := 0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	var api := SceneMultiplayer.new()
	api.server_relay = false
	api.allow_object_decoding = false
	get_tree().set_multiplayer(api, get_path())
	api.connected_to_server.connect(_joined)
	api.connection_failed.connect(_failed)
	api.server_disconnected.connect(_lost)
	api.peer_connected.connect(_connected)
	api.peer_disconnected.connect(_departed)

func _failed() -> void:
	stop("No se pudo conectar al anfitrión")

func _lost() -> void:
	stop("El anfitrión cerró la sesión")

func stop(reason := "Sin conexión") -> void:
	if peer:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		peer.close()
		peer = null
	local_id = 0
	members.clear()
	viewers.clear()
	request_ids.clear()
	pose_time.clear()
	action_id = 0
	viewing = false
	last_frame = 0
	frame_no = 0
	poses.clear()
	pending.clear()
	rates.clear()
	serial = 0
	deadline = 0
	status = reason
	changed.emit()

func start(address: String, data: Dictionary, hosting: bool, port := PORT) -> Error:
	stop()
	profile = data.duplicate(true)
	if not _valid(profile) or (not hosting and not address.strip_edges().is_valid_ip_address()):
		stop("Revisá la IP y el personaje")
		return ERR_INVALID_PARAMETER
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(port, 3) if hosting else peer.create_client(address.strip_edges(),port)
	if err != OK:
		stop("Error de red: " + error_string(err))
		return err
	multiplayer.multiplayer_peer = peer
	if hosting:
		local_id = 1
		members[1] = profile
		status = "Anfitrión · UDP %d" % port
	else:
		status = "Conectando…"
		deadline = Time.get_ticks_msec() + 10000
	changed.emit()
	return OK

func _valid(d: Dictionary) -> bool:
	if d.size() != 4 or not d.get("gear") is Array or d.gear.size() > 7:
		return false
	for piece: Variant in d.gear:
		if not piece is Array or piece.size() != 3:
			return false
		for v: Variant in piece:
			if not v is String or v.length() > 96 or not v.is_valid_identifier():
				return false
	return d.get("name") is String and d.get("hero") is String and d.get("level") is int and not d.name.is_empty() and d.name.length() <= 32 and d.hero.length() <= 32 and d.name == d.name.strip_escapes() and d.hero == d.hero.strip_escapes() and d.level >= 1 and d.level <= 100

func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	if deadline and now > deadline:
		stop("Sin respuesta. Revisá versión, dirección y cupo.")
	for id: int in pending.keys():
		if pending[id] < now:
			pending.erase(id)
			peer.disconnect_peer(id)

func _connected(id: int) -> void:
	if local_id == 1:
		pending[id] = Time.get_ticks_msec() + 6000

func _joined() -> void:
	_hello.rpc_id(1, VERSION, profile)

@rpc("any_peer","call_remote","reliable")
func _hello(version: String, data: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id != 1 or not pending.erase(id):
		return
	if version != VERSION or not _valid(data) or members.size() >= 4:
		peer.disconnect_peer(id)
		return
	members[id] = data
	_publish()

func _departed(id: int) -> void:
	request_ids.erase(id)
	pose_time.erase(id)
	viewers.erase(id)
	pending.erase(id)
	if local_id == 1 and members.erase(id):
		poses.erase(id)
		rates.erase(id)
		_publish.call_deferred()

func _publish() -> void:
	for id: int in members:
		if id != 1 and peer and peer.get_peer(id) and peer.get_peer(id).get_state() == ENetPacketPeer.STATE_CONNECTED:
			_roster.rpc_id(id,members)
	changed.emit()

@rpc("authority","call_remote","reliable")
func _roster(data: Dictionary) -> void:
	local_id = multiplayer.get_unique_id()
	deadline = 0
	status = "Conectado"
	members = data
	profile = members[local_id]
	for id: int in poses.keys():
		if not members.has(id):
			poses.erase(id)
	changed.emit()

func send_pose(zone: String, pos: Vector3, yaw: float, health: float, motion: int) -> void:
	if not local_id:
		return
	serial += 1
	var packet := [serial, zone, pos, yaw, health, motion]
	if local_id == 1:
		_accept(1, packet)
	else:
		_receive(local_id,packet)
		_submit.rpc_id(1,packet)

func _allowed(id: int, key: String, ms: int) -> bool:
	if not members.has(id):
		return false
	var now := Time.get_ticks_msec()
	if not rates.has(id):
		rates[id] = {}
	if rates[id].get(key,0) > now:
		return false
	rates[id][key] = now + ms
	return true

@rpc("any_peer","call_remote","unreliable_ordered",1)
func _submit(packet: Array) -> void:
	if local_id == 1:
		_accept(multiplayer.get_remote_sender_id(),packet)

func _accept(id: int, p: Array) -> void:
	if not _allowed(id,"pose",20) or p.size() != 6:
		return
	if not (p[0] is int and p[1] is String and p[2] is Vector3 and p[3] is float and p[4] is float and p[5] is int):
		return
	if p[1].length() > 80 or not p[2].is_finite() or p[2].length() > 100000 or not is_finite(p[3]) or not is_finite(p[4]) or p[4] < 0 or p[4] > 1 or p[5] not in [0,1,2,3]:
		return
	_receive(id,p)
	pose_time[id] = Time.get_ticks_msec()
	for target: int in members:
		if target != id and target != 1:
			_receive.rpc_id(target,id,p)

@rpc("authority","call_remote","unreliable",2)
func _receive(id: int, packet: Array) -> void:
	if members.has(id) and (not poses.has(id) or poses[id][0] < packet[0]):
		poses[id] = packet

func say(line: String) -> void:
	if local_id == 1:
		_relay(1,line)
	elif local_id:
		_request.rpc_id(1,line)

@rpc("any_peer","call_remote","reliable")
func _request(line: String) -> void:
	if local_id == 1:
		_relay(multiplayer.get_remote_sender_id(),line)

func _relay(id: int,line: String) -> void:
	if not _allowed(id,"chat",500) or line.length() > 180:
		return
	line = line.strip_escapes().strip_edges()
	if line.is_empty():
		return
	if line == "/aqui" and not poses.has(id):
		return
	for target: int in members:
		if target == 1:
			_line(id,line)
		else:
			_line.rpc_id(target,id,line)

@rpc("authority","call_remote","reliable")
func _line(id: int,line: String) -> void:
	if line == "/aqui" and poses.has(id):
		marker.emit(id, poses[id][2], poses[id][1])
	elif members.has(id):
		message.emit(id,line)

func update_profile(data: Dictionary) -> void:
	if not local_id or data == profile or not _valid(data):
		return
	if local_id == 1:
		profile = data
		members[1] = data
		_publish()
	else:
		_change.rpc_id(1,data)

@rpc("any_peer","call_remote","reliable")
func _change(data: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id == 1 and _allowed(id,"profile",350) and _valid(data):
		members[id] = data
		_publish()

# El invitado solicita una vista de solo lectura. El servidor nunca acepta entidades.
signal world_frame(sequence: int, region: String, center: Vector3, rows: Array)
var viewers := {}
var viewing := false
var last_frame := 0
var frame_no := 0

func watch(on: bool) -> void:
	if local_id <= 1:
		return
	viewing = on
	_watch.rpc_id(1,on)
	changed.emit()

@rpc("any_peer","call_remote","reliable")
func _watch(on: bool) -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id == 1 and members.has(id):
		if on:
			viewers[id] = true
		else:
			viewers.erase(id)

func broadcast_world(region: String, center: Vector3, rows: Array) -> void:
	if local_id != 1:
		return
	frame_no += 1
	for id: int in viewers:
		if poses.has(id) and poses[id][1] == region and center.distance_squared_to(poses[id][2]) <= 1600.0:
			_world.rpc_id(id,frame_no,region,center,rows)

@rpc("authority","call_remote","unreliable",3)
func _world(sequence: int, region: String, center: Vector3, rows: Array) -> void:
	if not viewing or sequence <= last_frame or rows.size() > 128 or not center.is_finite():
		return
	last_frame = sequence
	world_frame.emit(sequence,region,center,rows)

signal action_requested(id: int, key: String, direction: Vector3)
signal combat_fx(owner_id: int, zone: String, kind: String, start: Vector3, end: Vector3, tint: Color, seconds: float, amount: float)
var request_ids := {}
var pose_time := {}
var action_id := 0

func request_action(key: String, direction: Vector3) -> void:
	if viewing and local_id > 1:
		action_id += 1
		_action.rpc_id(1,action_id,key,direction)

func in_encounter(id: int, zone: String) -> bool:
	if zone.is_empty() or not viewers.has(id) or not poses.has(id) or not poses.has(1):
		return false
	var p: Array = poses[id]
	return p[1] == zone and poses[1][1] == zone and p[4] > 0 and p[2].distance_squared_to(poses[1][2]) <= 1600 and Time.get_ticks_msec() - int(pose_time.get(id,-2000)) < 800

@rpc("any_peer","call_remote","reliable",4)
func _action(seq: int,key: String,direction: Vector3) -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id != 1 or not viewers.has(id) or seq <= request_ids.get(id,0):
		return
	request_ids[id] = seq
	if not _allowed(id,"attack",70) or key.length() > 96 or not direction.is_finite() or absf(direction.length_squared()-1.0) > 0.02:
		return
	action_requested.emit(id,key,direction.normalized())

func effect(who: int,zone: String,kind: String,a: Vector3,b: Vector3,tint: Color,seconds: float,amount := 0.0) -> void:
	if local_id != 1:
		return
	if who != 1:
		combat_fx.emit(who,zone,kind,a,b,tint,seconds,amount)
	for id: int in viewers:
		if in_encounter(id,zone) and (id != who or kind == "impact"):
			_fx.rpc_id(id,who,zone,kind,a,b,tint,seconds,amount)

@rpc("authority","call_remote","reliable",5)
func _fx(who: int,zone: String,kind: String,a: Vector3,b: Vector3,tint: Color,seconds: float,amount: float) -> void:
	if viewing and a.is_finite() and b.is_finite() and is_finite(seconds) and seconds > 0 and seconds <= 6:
		combat_fx.emit(who,zone,kind,a,b,tint,seconds,amount)

signal kit_received(id: int, data: Dictionary)
signal channel_received(id: int, aim: Vector3)
signal stage_received(data: Array)
signal restored(life: float, mana: float, charge: float)

func equip(data: Dictionary) -> void:
	if local_id > 1 and viewing:
		_loadout.rpc_id(1,data)

@rpc("any_peer","call_remote","reliable",4)
func _loadout(data: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id == 1 and viewers.has(id) and _allowed(id,"kit",200) and data.size() <= 12 and var_to_bytes(data).size() <= 24576:
		kit_received.emit(id,data)

func aim(direction: Vector3) -> void:
	if local_id > 1 and viewing:
		_aim.rpc_id(1,direction)

@rpc("any_peer","call_remote","unreliable_ordered",6)
func _aim(direction: Vector3) -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id == 1 and viewers.has(id) and direction.is_finite() and (direction == Vector3.ZERO or absf(direction.length_squared()-1.0)<0.02):
		channel_received.emit(id,direction)

func presentation(who: int, zone: String, packet: Array, moving := false) -> void:
	if local_id != 1:
		return
	for id: int in viewers:
		if (who != id or packet[1] in ["healing","drain","flight","impact","chain_arc","explosion"]) and in_encounter(id,zone):
			if moving:
				_flying.rpc_id(id,packet)
			else:
				_stage.rpc_id(id,packet)

@rpc("authority","call_remote","unreliable",7)
func _flying(packet: Array) -> void:
	if viewing:
		stage_received.emit(packet)

@rpc("authority","call_remote","reliable",5)
func _stage(packet: Array) -> void:
	if viewing:
		stage_received.emit(packet)

func restore(id: int,life: float,mana: float,charge: float) -> void:
	if local_id == 1 and viewers.has(id):
		_restore.rpc_id(id,life,mana,charge)

@rpc("authority","call_remote","reliable",4)
func _restore(life: float,mana: float,charge: float) -> void:
	if viewing and is_finite(life) and is_finite(mana) and is_finite(charge):
		restored.emit(life,mana,charge)

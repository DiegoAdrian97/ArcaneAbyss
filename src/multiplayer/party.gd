extends Node
const MountMirror := preload("res://src/multiplayer/mount_mirror.gd")
## Canal aislado de presencia. Nunca recibe recursos, partidas ni objetos de inventario.
## Para entrar hay que probar que se conocen el código de la sala y la contraseña; ninguno de los dos viaja por la red.
signal changed
signal message(id: int, line: String)
signal marker(id: int, point: Vector3, zone: String)

signal dropped ## se cortó sin que nadie se fuera: conviene volver a entrar
signal ended ## el anfitrión cerró la sala o nos sacó
signal notice(line: String)

const VERSION := "coop-11" # subirlo cuando cambien los mensajes: Windows y Mac se entienden si coincide
const PORT := 27481
const Keys := preload("res://src/multiplayer/invite.gd")
var members := {}
var poses := {}
var rides := {} ## pasajero -> dueño de la montura; lo decide el anfitrión
const SEAT_REACH := 6.0
var status := "Sin conexión"
var peer: ENetMultiplayerPeer
var local_id := 0
var profile := {}
var deadline := 0
var pending := {}
var rates := {}
var serial := 0
var password := ""
var code := ""
var seats := 4
var locked := false
var token := "" ## con esto se recupera el lugar después de un corte
var refused := "" ## por qué el anfitrión dijo que no
var viewing_before := false
var _tokens := {} ## id -> token
var _saved := {} ## token -> {name, until}: lugares guardados a quien se le cortó
var _banned := {}
var _strikes := {} ## dirección -> [fallos, hasta]
var _mine: PackedByteArray
var _trusted := false
var _bye := false
const KEEP_SEAT := 130000
const REACH := 70.0 # metros del anfitrión en que se comparte el combate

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
	var inside := local_id > 1
	local_id = 0 # no hay a quién despedir
	viewing_before = viewing
	if refused != "":
		stop(refused)
	elif _bye or not inside:
		stop("El anfitrión cerró la sala" if _bye else "No se pudo conectar al anfitrión")
	else:
		stop("Se cortó la conexión")
		dropped.emit()
		return
	if inside:
		ended.emit()

## Irse avisando: el anfitrión cierra la sala para todos, el invitado libera su lugar.
func _farewell() -> bool:
	if local_id == 0 or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return false
	for id: int in (members.keys() if local_id == 1 else [1]):
		if id != local_id and _alive(id):
			if local_id == 1:
				_closing.rpc_id(id)
			else:
				_leaving.rpc_id(1)
			peer.get_peer(id).peer_disconnect_later()
	return true

## El saludo de despedida tarda un ida y vuelta: esa conexión se atiende un momento más y recién ahí se cierra.
var _old: Array = []

func _bury(now: int) -> void:
	for row: Array in _old.duplicate():
		var p: ENetMultiplayerPeer = row[0]
		if now > row[1] or p.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
			p.close()
			_old.erase(row)
		else:
			p.poll()

func _exit_tree() -> void:
	for row: Array in _old:
		row[0].close()

func _alive(id: int) -> bool:
	var p := peer.get_peer(id) if peer else null
	return p != null and p.get_state() == ENetPacketPeer.STATE_CONNECTED

@rpc("authority","call_remote","reliable")
func _closing() -> void:
	_bye = true

@rpc("any_peer","call_remote","reliable")
func _leaving() -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id == 1:
		_tokens.erase(id)

func stop(reason := "Sin conexión") -> void:
	if peer:
		var waiting := _farewell()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		if waiting:
			_old.append([peer, Time.get_ticks_msec() + 700])
		else:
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
	rides.clear()
	tale = {}
	pending.clear()
	rates.clear()
	serial = 0
	deadline = 0
	_tokens.clear()
	_saved.clear()
	_banned.clear()
	_strikes.clear()
	_trusted = false
	_bye = false
	_mine = PackedByteArray()
	locked = false
	status = reason
	changed.emit()

func start(address: String, data: Dictionary, hosting: bool, port := PORT, room := {}) -> Error:
	stop()
	password = String(room.get("password",""))
	code = String(room.get("code",""))
	seats = clampi(int(room.get("seats",4)),2,4)
	token = String(room.get("token",""))
	refused = ""
	profile = data.duplicate(true)
	if not _valid(profile) or (not hosting and not address.strip_edges().is_valid_ip_address()):
		stop("Revisá la IP y el personaje")
		return ERR_INVALID_PARAMETER
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(port, 8) if hosting else peer.create_client(address.strip_edges(),port,0,0,0,int(room.get("local",0)))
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
		deadline = Time.get_ticks_msec() + int(float(room.get("wait",10.0)) * 1000.0)
	changed.emit()
	return OK

func _valid(d: Dictionary) -> bool:
	if d.size() != (5 if d.has("look") else 4) or not d.get("gear") is Array or d.gear.size() > 7:
		return false
	if d.has("look"): # la apariencia: solo textos cortos; Rostro descarta lo que no conozca
		if not d.look is Dictionary or d.look.size() > 8:
			return false
		for key: Variant in d.look:
			if not key is String or not d.look[key] is String or key.length() > 32 or d.look[key].length() > 32:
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
	_bury(now)
	if deadline and now > deadline:
		stop("Sin respuesta. Revisá versión, dirección y cupo.")
	for id: int in pending.keys():
		if pending[id] < now:
			pending.erase(id)
			peer.disconnect_peer(id)
	if local_id == 1:
		_check_rides(now)
	for seat: String in _saved.keys():
		if _saved[seat].until < now:
			_saved.erase(seat)

func _connected(id: int) -> void:
	var p := peer.get_peer(id)
	if p:
		p.set_timeout(0, 5000, 12000) # un corte se nota en segundos, no en medio minuto
	if local_id == 1:
		var nonce := Crypto.new().generate_random_bytes(16)
		pending[id] = Time.get_ticks_msec() + 6000
		_nonces[id] = nonce
		_challenge.rpc_id(id, VERSION, nonce)

var _nonces := {}

func _joined() -> void:
	pass # el anfitrión habla primero

## Con código, código y contraseña. Por IP no hay código: alcanza la contraseña, o estar en la misma casa si no hay.
func _secret(with_code: bool) -> String:
	return "%s|%s" % [code if with_code else "", password]

@rpc("authority","call_remote","reliable")
func _challenge(version: String, nonce: PackedByteArray) -> void:
	if local_id != 0 or _trusted or nonce.size() != 16:
		return
	if version != VERSION:
		refused = "El anfitrión tiene otra versión del juego"
		stop(refused)
		return
	_mine = Crypto.new().generate_random_bytes(16)
	_hello.rpc_id(1, VERSION, profile, _mine, Keys.proof(_secret(true), nonce + _mine, "invitado"), Keys.seat(token, nonce + _mine))

@rpc("any_peer","call_remote","reliable")
func _hello(version: String, data: Dictionary, theirs: PackedByteArray, proof: PackedByteArray, place: PackedByteArray) -> void:
	var id := multiplayer.get_remote_sender_id()
	if local_id != 1 or not pending.erase(id):
		return
	var nonce: PackedByteArray = _nonces.get(id, PackedByteArray())
	_nonces.erase(id)
	var where := _address(id)
	var strikes: Array = _strikes.get(where, [0, 0])
	if version != VERSION:
		return _refuse(id, "El anfitrión tiene otra versión del juego")
	var known := func(seats_: Array) -> String: # el lugar se prueba, no se manda
		for s: String in seats_:
			if Keys.same(place, Keys.seat(s, nonce + theirs)):
				return s
		return ""
	var seat: String = known.call(_saved.keys() + _tokens.values())
	if seat == "" and strikes[0] >= 5 and Time.get_ticks_msec() < strikes[1]:
		return _refuse(id, "Demasiados intentos. Probá en un minuto.")
	if theirs.size() != 16 or nonce.is_empty():
		return _refuse(id, "Pedido inválido")
	var by_code := Keys.same(proof, Keys.proof(_secret(true), nonce + theirs, "invitado"))
	var by_ip := code != "" and Keys.same(proof, Keys.proof(_secret(false), nonce + theirs, "invitado")) \
			and (password != "" or preload("res://src/multiplayer/link.gd").home(peer.get_peer(id).get_remote_address()))
	if not by_code and not by_ip:
		_strikes[where] = [strikes[0] + 1 if Time.get_ticks_msec() < strikes[1] else 1, Time.get_ticks_msec() + 60000]
		return _refuse(id, "Contraseña incorrecta" if password != "" else "Hace falta el código de invitación")
	if not _valid(data):
		return _refuse(id, "Personaje inválido")
	if known.call(_banned.keys()) != "":
		return _refuse(id, "El anfitrión te sacó de la sala")
	for s: String in _saved: # se le cerró el juego: perdió la prueba, pero sabe entrar y se llama igual
		if seat == "" and _saved[s].name == data.name:
			seat = s
	var back := seat != ""
	if back:
		for old: int in _tokens.keys(): # el corte todavía no se había notado de este lado
			if _tokens[old] == seat:
				_tokens.erase(old)
				members.erase(old)
				_forget(old)
				peer.disconnect_peer(old)
		_saved.erase(seat)
	elif locked:
		return _refuse(id, "La sala está cerrada")
	elif members.size() + _saved.size() >= seats:
		return _refuse(id, "La sala está llena")
	else:
		seat = Crypto.new().generate_random_bytes(16).hex_encode()
	_tokens[id] = seat
	members[id] = data
	if not tale.is_empty():
		_tale.rpc_id.call_deferred(id, tale)
	_welcome.rpc_id(id, Keys.proof(_secret(by_code), theirs + nonce, "anfitrion"), nonce, seat)
	_say_all("%s %s" % [data.name, "volvió" if back else "se unió"])
	_publish()

func _address(id: int) -> String:
	var p := peer.get_peer(id)
	if not p:
		return ""
	var ip := p.get_remote_address()
	return "%s:%d" % [ip, p.get_remote_port()] if ip.trim_prefix("::ffff:") == "127.0.0.1" else ip # por el camino largo todos llegan desde acá

func _refuse(id: int, why: String) -> void:
	_denied.rpc_id(id, why)
	var p := peer.get_peer(id)
	if p:
		p.peer_disconnect_later()

@rpc("authority","call_remote","reliable")
func _denied(why: String) -> void:
	if not _trusted:
		refused = why.left(120)

## El anfitrión también prueba que es el de la sala: si no, cualquiera podría hacerse pasar.
@rpc("authority","call_remote","reliable")
func _welcome(proof: PackedByteArray, nonce: PackedByteArray, seat: String) -> void:
	if local_id != 0 or _mine.size() != 16 or not Keys.same(proof, Keys.proof(_secret(true), _mine + nonce, "anfitrion")):
		refused = "Esa sala no es la del código"
		stop(refused)
		return
	_trusted = true
	token = seat.left(64)

func kick(id: int) -> void:
	if local_id != 1 or id == 1 or not members.has(id) or not _tokens.has(id):
		return
	_banned[_tokens[id]] = true
	lock(true) # todavía tiene el código
	notice.emit("La sala quedó cerrada para que no vuelva a entrar")
	_tokens.erase(id)
	_kicked.rpc_id(id)
	peer.get_peer(id).peer_disconnect_later()

@rpc("authority","call_remote","reliable")
func _kicked() -> void:
	refused = "El anfitrión te sacó de la sala"

func lock(on: bool) -> void:
	locked = on
	changed.emit()

func _say_all(line: String) -> void:
	for id: int in members:
		if id == 1:
			notice.emit(line)
		elif _alive(id):
			_notice.rpc_id(id, line)

@rpc("authority","call_remote","reliable")
func _notice(line: String) -> void:
	if _trusted:
		notice.emit(line.left(120))

func _forget(id: int) -> void:
	request_ids.erase(id)
	pose_time.erase(id)
	viewers.erase(id)
	pending.erase(id)
	_nonces.erase(id)
	poses.erase(id)
	rates.erase(id)
	for passenger: int in rides.keys():
		if passenger == id or rides[passenger] == id:
			rides.erase(passenger)
	_send_rides.call_deferred()

func _departed(id: int) -> void:
	_forget(id)
	if local_id != 1 or not members.has(id):
		return
	var who: String = members[id].name
	members.erase(id)
	if _tokens.has(id): # se cortó sin despedirse: se le guarda el lugar
		_saved[_tokens[id]] = {"name": who, "until": Time.get_ticks_msec() + KEEP_SEAT}
		_tokens.erase(id)
		_say_all("%s perdió la conexión. Se le guarda el lugar." % who)
	else:
		_say_all("%s se fue" % who)
	_publish.call_deferred()

func _publish() -> void:
	for id: int in members:
		if id != 1 and _alive(id):
			_roster.rpc_id(id,members)
	_send_rides()
	changed.emit()

@rpc("authority","call_remote","reliable")
func _roster(data: Dictionary) -> void:
	if not _trusted or not data.has(multiplayer.get_unique_id()):
		return
	local_id = multiplayer.get_unique_id()
	deadline = 0
	status = "Conectado"
	members = data
	profile = members[local_id]
	for id: int in poses.keys():
		if not members.has(id):
			poses.erase(id)
	changed.emit()

func send_pose(zone: String, pos: Vector3, yaw: float, health: float, motion: int, sheathed := false, mount: Array = [], cloaked := false) -> void:
	if not local_id:
		return
	serial += 1
	var packet := [serial, zone, pos, yaw, health, motion, sheathed, mount, cloaked]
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
	if not _allowed(id,"pose",20) or p.size() not in [8,9] or (p.size()==9 and not p[8] is bool):
		return
	if not (p[0] is int and p[1] is String and p[2] is Vector3 and p[3] is float and p[4] is float and p[5] is int):
		return
	if p[1].length() > 80 or not p[2].is_finite() or p[2].length() > 100000 or not is_finite(p[3]) or not is_finite(p[4]) or p[4] < 0 or p[4] > 1 or p[5] not in [0,1,2,3] or not p[6] is bool or not MountMirror.valid(p[7]):
		return
	if not p[7].is_empty() and p[7][2].origin.distance_to(p[2]) > (10.0 if p[7][1] else 90.0): # el animal va donde va su dueño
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
var far := func(_id: int) -> bool: return false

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
		if far.call(id) and frame_no % 3 != 0: # por el camino largo va la tercera parte
			continue
		if poses.has(id) and poses[id][1] == region and center.distance_squared_to(poses[id][2]) <= REACH * REACH:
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
	return p[1] == zone and poses[1][1] == zone and p[4] > 0 and p[2].distance_squared_to(poses[1][2]) <= REACH * REACH and Time.get_ticks_msec() - int(pose_time.get(id,-2000)) < 800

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

# --- Lo que el invitado vive en el mundo del anfitrión ---

signal hurt(hit: Array) ## un enemigo del anfitrión lo alcanzó
signal rewarded(kill: Dictionary) ## cayó un enemigo cerca: experiencia y botín propios
signal shown(kind: String, data: Array) ## avisos en el suelo, disparos y rayos
signal story(data: Dictionary) ## misión, dónde está el anfitrión y su mazmorra
var tale := {}

func send_hurt(id: int, hit: Array) -> void:
	if local_id == 1 and viewers.has(id):
		_hurt.rpc_id(id, hit)

@rpc("authority","call_remote","reliable",5)
func _hurt(hit: Array) -> void:
	if viewing and hit.size() == 9:
		hurt.emit(hit)

func send_kill(zone: String, kill: Dictionary) -> void:
	for id: int in viewers:
		if in_encounter(id, zone):
			_killed.rpc_id(id, kill)

@rpc("authority","call_remote","reliable",5)
func _killed(kill: Dictionary) -> void:
	if viewing:
		rewarded.emit(kill)

func show(kind: String, zone: String, data: Array) -> void:
	for id: int in viewers:
		if in_encounter(id, zone):
			_shown.rpc_id(id, kind, data)

@rpc("authority","call_remote","reliable",5)
func _shown(kind: String, data: Array) -> void:
	if viewing:
		shown.emit(kind, data)

func tell(data: Dictionary) -> void:
	if local_id != 1 or data == tale:
		return
	tale = data
	for id: int in members:
		if id != 1 and _alive(id):
			_tale.rpc_id(id, data)

@rpc("authority","call_remote","reliable")
func _tale(data: Dictionary) -> void:
	if _trusted:
		tale = data
		story.emit(data)

# Operaciones de grupo. Solo el anfitrión publica el estado confirmado.
signal group_request(sender: int, feature: String, action: String, data: Dictionary)
signal group_update(feature: String, action: String, data: Dictionary)

func ask_group(feature: String, action: String, data := {}) -> void:
	if local_id == 1:
		group_request.emit(1,feature,action,data)
	elif local_id > 1:
		_group_ask.rpc_id(1,feature,action,data)

@rpc("any_peer","call_remote","reliable",4)
func _group_ask(feature: String, action: String, data: Dictionary) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if local_id != 1 or not members.has(sender) or feature not in ["rescue","trade","scene","story","duel"] or action.length()>24 or var_to_bytes(data).size()>49152:
		return
	if _allowed(sender,"group_"+feature+"_"+action,80):
		group_request.emit(sender,feature,action,data)

func tell_group(target: int, feature: String, action: String, data := {}) -> void:
	if local_id != 1:
		return
	if target == 1:
		group_update.emit(feature,action,data)
	elif members.has(target):
		_group_tell.rpc_id(target,feature,action,data)

@rpc("authority","call_remote","reliable",4)
func _group_tell(feature: String, action: String, data: Dictionary) -> void:
	if feature in ["rescue","trade","scene","story","duel"] and var_to_bytes(data).size()<=(262144 if feature in ["scene","story"] else 49152):
		group_update.emit(feature,action,data)

# --- Asiento trasero ---

## Pedir subir a la montura de `driver`; 0 = bajarse.
func ask_ride(driver: int) -> void:
	if local_id == 1:
		_ride(1, driver)
	elif local_id > 1:
		_ride_ask.rpc_id(1, driver)

@rpc("any_peer","call_remote","reliable",4)
func _ride_ask(driver: int) -> void:
	if local_id == 1:
		_ride(multiplayer.get_remote_sender_id(), driver)

func _ride(id: int, driver: int) -> void:
	if driver == 0:
		if rides.erase(id):
			_send_rides()
		return
	if id == driver or rides.has(id) or rides.has(driver) or id in rides.values() or driver in rides.values():
		return
	if not _can_share(id, driver) or _mounted(id) or (poses[id][2] as Vector3).distance_to(poses[driver][2]) > SEAT_REACH:
		return
	rides[id] = driver
	_send_rides()

func _mounted(id: int) -> bool:
	var mount: Array = poses[id][7]
	return not mount.is_empty() and mount[1]

## Los dos en la sala, en el mismo lugar, en pie, y el dueño montado.
func _can_share(passenger: int, driver: int) -> bool:
	for id: int in [passenger, driver]:
		if not members.has(id) or not poses.has(id) or poses[id][1] == "" or poses[id][4] <= 0.0:
			return false
	return poses[passenger][1] == poses[driver][1] and _mounted(driver)

func _check_rides(now: int) -> void:
	var changes := false
	for passenger: int in rides.keys():
		var driver: int = rides[passenger]
		var lost := driver != 1 and now - int(pose_time.get(driver, 0)) > 3000
		if lost or not _can_share(passenger, driver):
			rides.erase(passenger)
			changes = true
	if changes:
		_send_rides()

func _send_rides() -> void:
	if local_id != 1:
		return
	for id: int in members:
		if id != 1 and _alive(id):
			_rides.rpc_id(id, rides)

@rpc("authority","call_remote","reliable",4)
func _rides(data: Dictionary) -> void:
	if _trusted:
		rides = data

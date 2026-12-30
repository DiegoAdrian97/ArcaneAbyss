extends Node
## Une dos equipos sin tocar el router. El anfitrión y el invitado se avisan por el punto de encuentro (cifrado con el código) en qué
## dirección los ve internet; después los dos se mandan paquetes a la vez y cada router deja pasar la respuesta. Si la red no lo
## permite, los mismos paquetes de ENet viajan por el punto de encuentro. Si se corta, vuelve solo.

signal changed

const Invite := preload("res://src/multiplayer/invite.gd")
const Rendezvous := preload("res://src/multiplayer/rendezvous.gd")
const STUN: Array = [["stun.l.google.com", 19302], ["stun.cloudflare.com", 3478]]
const RETRY: Array[float] = [1.0, 2.0, 4.0, 8.0, 12.0]
const GIVE_UP := 120.0 ## segundos intentando volver
const BUNDLE := 0.066 ## cada cuánto sale lo que va por el punto de encuentro
const MAX_TUNNELS := 6

var net ## Party
var invite: RefCounted ## Invite
var hosting := false
var busy := false ## buscando sala o volviendo a entrar
var relayed := false ## el invitado está usando el camino largo
var _meet := Rendezvous.new()
var _run := 0 ## cada pedido nuevo cancela al anterior
var _port := 0
var _seen: Array = [] ## [ip, puerto] con que nos ve internet
var _me := ""
var _answer := {}
var _tunnels: Dictionary[String, Dictionary] = {}
var _punch: Array[Dictionary] = []
var _tick := 0.0
var _keep := 0.0
var _again := {}
var _last := ["", ""] ## [código, lugar] de la última sala: volver a entrar a mano recupera el lugar
var _stun_ip := ""


func bind(party: Node) -> void:
	net = party
	add_child(_meet)
	_meet.received.connect(_mail)
	net.dropped.connect(_dropped)
	net.ended.connect(_ended)


# --- Lo que se elige en la pantalla ---

func leave() -> void:
	_run += 1
	busy = false
	_again = {}
	net.stop()
	var run := _run
	if not _tunnels.is_empty(): # la despedida también viaja por ahí
		await get_tree().create_timer(0.8, true, false, true).timeout
		if run != _run:
			return
	_close()

## El anfitrión cerró la sala o nos sacó.
func _ended() -> void:
	_run += 1
	busy = false
	_again = {}
	_close()

func _close() -> void:
	hosting = false
	relayed = false
	invite = null
	_tunnels.clear()
	_punch.clear()
	_meet.close()
	changed.emit()

func host(profile: Dictionary, password: String, seats: int, code := "") -> Error:
	leave()
	_run += 1 # que la despedida pendiente no cierre lo nuevo
	_close()
	var run := _run
	busy = true
	var raw := Invite.clean(code)
	invite = Invite.of(raw if raw != "" else Invite.fresh())
	net.status = "Preparando la sala…"
	changed.emit()
	var err := ERR_CANT_CREATE
	for port in range(net.PORT, net.PORT + 8): # otra partida en la misma PC puede tener el primero
		_seen = await _look(port)
		if run != _run:
			return ERR_BUSY
		err = net.start("", profile, true, port, {"password": password, "code": invite.code, "seats": seats})
		if err == OK:
			_port = port
			break
	busy = false
	if err != OK:
		_close()
		return err
	hosting = true
	_meet.open(invite.topic + "/a")
	changed.emit()
	return OK

## `where` es un código de invitación o, en la misma red, la IP del anfitrión.
func join(profile: Dictionary, where: String, password: String) -> Error:
	leave()
	_run += 1
	_close()
	var raw := Invite.clean(where)
	var ip := where.strip_edges()
	if raw == "" and not ip.is_valid_ip_address():
		net.stop("Ese código no existe. Son 12 letras y números.")
		return ERR_INVALID_PARAMETER
	_again = {"profile": profile, "code": raw, "ip": ip, "password": password, "token": _last[1] if raw == _last[0] else ""}
	busy = true
	changed.emit()
	return await _enter(_run)

func _enter(run: int) -> Error:
	var a := _again
	if a.code == "":
		return await _try(run, a.ip, net.PORT, 0, 8.0)
	invite = Invite.of(a.code)
	_me = Crypto.new().generate_random_bytes(6).hex_encode()
	_answer = {}
	relayed = false
	_meet.open("%s/i/%s" % [invite.topic, _me])
	_say("Buscando la sala…")
	var probe := PacketPeerUDP.new()
	probe.bind(0)
	_port = probe.get_local_port()
	probe.close()
	_seen = await _look(_port)
	var until := Time.get_ticks_msec() + 14000
	var next := 0
	while _answer.is_empty():
		if run != _run:
			return ERR_BUSY
		var now := Time.get_ticks_msec()
		if now > until:
			_fail(run, "No hay ninguna sala abierta con ese código" if _meet.ready_count() > 0 else "Sin internet: no se pudo buscar la sala")
			return ERR_TIMEOUT
		if now > next and _meet.ready_count() > 0:
			next = now + 1500
			_post("%s/a" % invite.topic, {"t": "entrar", "de": _me, "ve": _seen, "lan": _lan(), "p": _port})
		await get_tree().process_frame
	if _answer.get("v", "") != net.VERSION:
		_fail(run, "El anfitrión tiene otra versión del juego")
		return ERR_UNAVAILABLE
	for way: Array in _ways():
		_say("Conectando…")
		if await _try(run, way[0], way[1], _port, way[2]) == OK:
			_meet.close() # directo: ya no hace falta
			return OK
		if run != _run:
			return ERR_BUSY
		if net.refused != "":
			_fail(run, net.refused)
			return ERR_UNAUTHORIZED
	# Ningún camino directo: por el punto de encuentro.
	_say("Conectando por el camino largo…")
	relayed = true
	var udp := UDPServer.new()
	udp.listen(0, "127.0.0.1")
	_tunnels["casa"] = {"server": udp, "udp": null, "out": PackedByteArray(), "last": Time.get_ticks_msec(), "to": "%s/a" % invite.topic, "box": int(_answer.get("box", 0))}
	if await _try(run, "127.0.0.1", udp.get_local_port(), 0, 15.0) == OK:
		return OK
	if run == _run:
		relayed = false
		_tunnels.clear()
		_fail(run, net.refused if net.refused != "" else "No se pudo llegar al anfitrión")
	return ERR_CANT_CONNECT

func _try(run: int, ip: String, port: int, local: int, seconds: float) -> Error:
	var a := _again
	net.refused = ""
	if net.start(ip, a.profile, false, port, {"password": a.password, "code": a.code, "local": local, "wait": seconds, "token": a.get("token", "")}) != OK:
		if run == _run:
			_fail(run, net.status)
		return ERR_CANT_CONNECT
	while run == _run and net.peer != null and net.local_id == 0:
		await get_tree().process_frame
	if run != _run:
		return ERR_BUSY
	if net.local_id == 0:
		if a.code == "":
			_fail(run, net.refused if net.refused != "" else "No se pudo llegar a esa IP")
		return ERR_CANT_CONNECT
	busy = false
	a["token"] = net.token
	_last = [a.code, net.token]
	if a.get("view", false):
		net.watch(true)
	changed.emit()
	return OK

func _say(text: String) -> void:
	net.status = text if not _again.has("since") else "Se cortó la conexión. Volviendo a entrar…"
	changed.emit()

func _fail(run: int, why: String) -> void:
	if run != _run or _again.has("since") and net.refused == "": # volviendo: `_dropped` decide cuándo rendirse
		return
	_run += 1
	busy = false
	_again = {}
	_close()
	net.stop(why)


# --- Volver sin que nadie toque nada ---

func _dropped() -> void:
	if _again.is_empty():
		return
	var run := _run
	busy = true
	_again["since"] = Time.get_ticks_msec()
	_again["view"] = net.viewing_before
	_say("")
	var n := 0
	while run == _run and Time.get_ticks_msec() - int(_again.since) < GIVE_UP * 1000.0:
		await get_tree().create_timer(RETRY[mini(n, RETRY.size() - 1)], true, false, true).timeout
		n += 1
		if run != _run:
			return
		_tunnels.clear()
		if await _enter(run) == OK:
			_again.erase("since")
			_again.erase("view")
			net.status = "Conectado de nuevo"
			changed.emit()
			return
		if run == _run:
			busy = true
			_say("")
	if run == _run:
		_again.erase("since")
		_fail(run, "Se perdió la conexión con el anfitrión")


# --- Cómo nos ve internet ---

## Pregunta desde el mismo puerto que va a usar el juego: el router recuerda la salida unos segundos.
func _look(port: int) -> Array:
	var udp := PacketPeerUDP.new()
	if udp.bind(port) != OK:
		return []
	var ask := PackedByteArray([0, 1, 0, 0, 0x21, 0x12, 0xA4, 0x42]) + Crypto.new().generate_random_bytes(12)
	for server: Array in STUN:
		var id := IP.resolve_hostname_queue_item(server[0], IP.TYPE_IPV4)
		var until := Time.get_ticks_msec() + 2500
		while IP.get_resolve_item_status(id) == IP.RESOLVER_STATUS_WAITING and Time.get_ticks_msec() < until:
			await get_tree().process_frame
		var ip := IP.get_resolve_item_address(id) if IP.get_resolve_item_status(id) == IP.RESOLVER_STATUS_DONE else ""
		IP.erase_resolve_item(id)
		if ip == "":
			continue
		udp.set_dest_address(ip, server[1])
		var next := 0
		until = Time.get_ticks_msec() + 1600
		while Time.get_ticks_msec() < until:
			if Time.get_ticks_msec() >= next:
				udp.put_packet(ask)
				next = Time.get_ticks_msec() + 500
			while udp.get_available_packet_count() > 0:
				var seen := parse_stun(udp.get_packet(), ask.slice(8))
				if not seen.is_empty():
					_stun_ip = ip
					udp.close()
					return seen
			await get_tree().process_frame
	udp.close()
	return []

static func parse_stun(p: PackedByteArray, id: PackedByteArray) -> Array:
	if p.size() < 32 or p[0] != 1 or p[1] != 1 or p.slice(8, 20) != id:
		return []
	var at := 20
	while at + 4 <= p.size():
		var kind := (p[at] << 8) | p[at + 1]
		var size := (p[at + 2] << 8) | p[at + 3]
		if kind == 0x20 and size >= 8 and at + 12 <= p.size() and p[at + 5] == 1:
			return ["%d.%d.%d.%d" % [p[at + 8] ^ 0x21, p[at + 9] ^ 0x12, p[at + 10] ^ 0xA4, p[at + 11] ^ 0x42], ((p[at + 6] << 8) | p[at + 7]) ^ 0x2112]
		at += 4 + size + (4 - size % 4) % 4
	return []

## Direcciones de esta PC dentro de su casa.
static func _lan() -> Array:
	var out := []
	var fake := OS.get_environment("ARCANE_COOP_LAN") # pruebas en una sola máquina
	if fake != "":
		return [fake]
	for ip in IP.get_local_addresses():
		if home(ip) and ip != "127.0.0.1" and out.size() < 6:
			out.append(ip)
	return out

static func home(ip: String) -> bool:
	var n := ip.trim_prefix("::ffff:").split(".")
	if n.size() != 4:
		return ip in ["::1", "0:0:0:0:0:0:0:1"]
	var a := n[0].to_int()
	var b := n[1].to_int()
	return a == 10 or a == 127 or a == 192 and b == 168 or a == 172 and b >= 16 and b <= 31

## Por dónde probar: [ip, puerto, segundos].
func _ways() -> Array:
	var out := []
	if OS.get_environment("ARCANE_COOP_LEJOS") != "": # para probar el camino largo
		return out
	var port := int(_answer.get("p", 0))
	for theirs: Variant in _answer.get("lan", []):
		for mine: String in _lan():
			if theirs is String and home(theirs) and theirs.get_slice(".", 0) == mine.get_slice(".", 0) and theirs.get_slice(".", 1) == mine.get_slice(".", 1) \
					and theirs.get_slice(".", 2) == mine.get_slice(".", 2) and not out.any(func(w: Array) -> bool: return w[0] == theirs):
				out.append([theirs, port, 2.5])
	var seen: Array = _spot(_answer.get("ve"))
	if not seen.is_empty():
		out.append([seen[0], seen[1], 5.0])
	return out

## [ip, puerto] recibido de afuera, solo si es una dirección de internet de verdad.
static func _spot(v: Variant) -> Array:
	if not v is Array or v.size() != 2 or not v[0] is String or not v[0].is_valid_ip_address() or not (v[1] is int or v[1] is float):
		return []
	var port := int(v[1])
	return [] if home(v[0]) or port < 1024 or port > 65535 else [v[0], port]


# --- Correo del punto de encuentro ---

## Un byte de clase: 1 aviso (JSON), 2 paquetes del juego.
func _post(topic: String, data: Dictionary) -> void:
	_meet.send(topic, invite.seal(PackedByteArray([1]) + JSON.stringify(data).to_utf8_buffer()))

func _mail(box: int, sealed: PackedByteArray) -> void:
	if invite == null:
		return
	var raw: PackedByteArray = invite.open(sealed)
	if raw.size() < 2:
		return
	if raw[0] == 2:
		_unpack(raw, box)
		return
	var d: Variant = JSON.parse_string(raw.slice(1).get_string_from_utf8())
	if raw[0] != 1 or not d is Dictionary:
		return
	if hosting and d.get("t") == "entrar" and d.get("de") is String and (d.de as String).length() == 12 and (d.de as String).is_valid_hex_number():
		_post("%s/i/%s" % [invite.topic, d.de], {"t": "anfitrion", "ve": _seen, "lan": _lan(), "p": _port, "v": net.VERSION})
		var spot := _spot(d.get("ve"))
		if not spot.is_empty() and _punch.size() < 8 and not _punch.any(func(q: Dictionary) -> bool: return q.ip == spot[0] and q.port == spot[1]):
			_punch.append({"ip": spot[0], "port": spot[1], "until": Time.get_ticks_msec() + 9000})
	elif not hosting and d.get("t") == "anfitrion" and _answer.is_empty() \
			and d.get("v") is String and d.get("p") is float and d.get("lan") is Array and d.lan.size() <= 6:
		_answer = d
		_answer["box"] = box


func _process(delta: float) -> void:
	_tick += delta
	_keep += delta
	if hosting and net.peer:
		if _tick >= BUNDLE:
			var knock := "abyss".to_utf8_buffer()
			for q in _punch:
				net.peer.host.socket_send(q.ip, q.port, knock) # abre nuestro lado para lo que él mande
			_punch = _punch.filter(func(q: Dictionary) -> bool: return Time.get_ticks_msec() < q.until)
		if _keep > 15.0 and _stun_ip != "": # que el router no olvide la salida mientras se espera gente
			_keep = 0.0
			net.peer.host.socket_send(_stun_ip, STUN[0][1], PackedByteArray([0, 1, 0, 0, 0x21, 0x12, 0xA4, 0x42]) + Crypto.new().generate_random_bytes(12))
	for id: String in _tunnels.keys():
		var t := _tunnels[id]
		if t.server:
			t.server.poll()
			if t.udp == null and t.server.is_connection_available():
				t.udp = t.server.take_connection()
		var udp: PacketPeerUDP = t.udp
		while udp and udp.get_available_packet_count() > 0:
			var one := udp.get_packet()
			if t.out.size() < 48000 and one.size() < 4096: # de más se pierde, como en cualquier red: ENet lo repite si importa
				t.out.append_array(PackedByteArray([one.size() >> 8, one.size() & 255]) + one)
		if _tick >= BUNDLE and not t.out.is_empty() and invite:
			var from: PackedByteArray = _me.hex_decode() if not hosting else PackedByteArray([0, 0, 0, 0, 0, 0])
			_meet.send(t.to, invite.seal(PackedByteArray([2]) + from + t.out.compress(FileAccess.COMPRESSION_DEFLATE)), t.box)
			t.out = PackedByteArray()
		if hosting and Time.get_ticks_msec() - int(t.last) > 25000:
			_tunnels.erase(id)
	if _tick >= BUNDLE:
		_tick = 0.0

func _unpack(raw: PackedByteArray, box: int) -> void:
	if raw.size() < 8:
		return
	var id := raw.slice(1, 7).hex_encode() if hosting else "casa"
	if hosting and not _tunnels.has(id):
		if _tunnels.size() >= MAX_TUNNELS:
			return
		var udp := PacketPeerUDP.new()
		udp.bind(0, "127.0.0.1")
		udp.set_dest_address("127.0.0.1", _port)
		_tunnels[id] = {"server": null, "udp": udp, "out": PackedByteArray(), "last": 0, "to": "%s/i/%s" % [invite.topic, id], "box": -1}
	if not _tunnels.has(id) or _tunnels[id].udp == null:
		return
	var t := _tunnels[id]
	t.last = Time.get_ticks_msec()
	if hosting:
		t.box = box # se le contesta por donde escribe
	var data := raw.slice(7).decompress_dynamic(131072, FileAccess.COMPRESSION_DEFLATE)
	var at := 0
	while at + 2 <= data.size():
		var size := (data[at] << 8) | data[at + 1]
		if size == 0 or at + 2 + size > data.size():
			return
		t.udp.put_packet(data.slice(at + 2, at + 2 + size))
		at += 2 + size

## ¿Ese participante entra por el punto de encuentro? Ahí va menos detalle.
func is_far(id: int) -> bool:
	if not hosting or net.peer == null or id == 1:
		return false
	var p: ENetPacketPeer = net.peer.get_peer(id)
	return p != null and _tunnels.values().any(func(t: Dictionary) -> bool: return t.udp and t.udp.get_local_port() == p.get_remote_port())

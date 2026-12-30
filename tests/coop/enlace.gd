extends SceneTree
## Dos procesos: godot --headless --path . -s res://tests/coop/enlace.gd -- anfitrion|invitado CASO CODIGO
## Lo lanza enlace.sh.
var net: Node
var link: Node
var who := ""
var case_ := ""
var lines: Array[String] = []

func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	var a := OS.get_cmdline_user_args()
	who = a[0]
	case_ = a[1]
	net = (load("res://src/multiplayer/party.gd") as GDScript).new()
	net.name = "Party"
	link = (load("res://src/multiplayer/link.gd") as GDScript).new()
	link.name = "Link"
	root.add_child(net)
	root.add_child(link)
	link.bind(net)
	net.notice.connect(func(l: String) -> void: lines.append(l))
	net.message.connect(func(_i: int, l: String) -> void: lines.append(l))
	var me := {"name": who, "hero": "Arcano", "level": 5, "gear": []}
	if who == "anfitrion":
		var err: Error = await link.host(me, "clave" if case_ == "clave" else "", 2, a[2])
		_say("sala", err == OK and net.local_id == 1)
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t < 60000:
			await create_timer(0.05).timeout
			net.send_pose("valle", Vector3(1, 0, 1), 0.0, 1.0, 0)
			if case_ == "llena" and net.members.size() == 2 and not net.locked:
				net.lock(true)
			if case_ == "sacar" and net.members.size() == 2 and net.poses.size() == 2:
				for id: int in net.members:
					if id != 1:
						net.kick(id)
						break
			if lines.has("chau"):
				break
		_say("mensajes", true, ", ".join(lines))
		link.leave()
		await create_timer(1.0).timeout
		quit()
		return
	var t0 := Time.get_ticks_msec()
	if case_ == "clave":
		await link.join(me, a[2], "otra")
		_say("contraseña mala no entra", net.local_id == 0 and net.status == "Contraseña incorrecta", net.status)
		await link.join(me, a[2], "clave")
	else:
		await link.join(me, a[2], "")
	_say("entra", net.local_id > 1, "%s, %.1f s, largo %s" % [net.status, (Time.get_ticks_msec() - t0) / 1000.0, link.relayed])
	if case_ == "lejos":
		_say("por el camino largo", link.relayed)
	for i in 40:
		await create_timer(0.05).timeout
		net.send_pose("valle", Vector3(2, 0, 3), 0.5, 0.7, 1)
	if case_ == "sacar":
		await create_timer(1.0).timeout
		_say("lo sacaron y no vuelve", net.local_id == 0 and not link.busy, net.status)
		await link.join(me, a[2], "")
		_say("no puede volver", net.local_id == 0, net.status)
		quit()
		return
	_say("se ven", net.poses.size() == 2, str(net.poses.size()))
	if case_ in ["corte", "lejos"]:
		net.watch(true)
		await create_timer(0.3).timeout
		var id: int = net.local_id
		net.peer.host.destroy() # como si se cayera la red
		net._lost()
		t0 = Time.get_ticks_msec()
		while net.local_id == 0 and Time.get_ticks_msec() - t0 < 60000:
			await create_timer(0.1).timeout
		await create_timer(0.5).timeout
		_say("vuelve solo", net.local_id > 1 and net.local_id != id and net.viewing, "%s en %.1f s" % [net.status, (Time.get_ticks_msec() - t0) / 1000.0])
		_say("sigue siendo uno", net.members.size() == 2, str(net.members.size()))
	net.say("chau")
	t0 = Time.get_ticks_msec()
	while net.local_id != 0 and Time.get_ticks_msec() - t0 < 5000:
		await create_timer(0.05).timeout
	await create_timer(2.0).timeout
	_say("cierre sin reintentos", net.local_id == 0 and not link.busy, net.status)
	quit()

func _say(what: String, good: bool, extra := "") -> void:
	print("%s %s: %s  %s" % ["OK" if good else "FALLA", who, what, extra])

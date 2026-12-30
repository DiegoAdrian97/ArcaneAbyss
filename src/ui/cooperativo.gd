extends UiScreen
## Crear una sala o entrar a una con el código. Con la sala abierta: el código para pasar, quién está y el chat.

const Invite := preload("res://src/multiplayer/invite.gd")
const FIELD := Vector2(420, 50)
var where: LineEdit
var password: LineEdit
var room_password: LineEdit
var input: LineEdit
var status: Label
var messages: Label
var people: VBoxContainer
var door: Control
var inside: Control
var watch_button: Button
var lock_button: Button
var go_button: Button
var code_row: Control
var code_label: Label
var leave: Button
var duel_accept: Button
var duel_decline: Button
var duel_giveup: Button
var seats := 4

func _init() -> void:
	title = "Cooperativo"
	dim = 0.85

func _fill() -> void:
	var col := UiKit.vbox(16)
	col.custom_minimum_size.x = 960
	body.add_child(col)
	status = UiKit.label("", UiKit.BODY, UiKit.BONE)
	col.add_child(status)

	door = UiKit.hbox(56)
	col.add_child(door)
	var enter := _side(door, "Entrar a una sala")
	where = _field("ABCD-EFGH-JKLM", 40)
	where.text_submitted.connect(func(_t: String) -> void: _join())
	enter.add_child(UiKit.label("Código de invitación", UiKit.SMALL, UiKit.ASH))
	enter.add_child(where)
	password = _field("Solo si la sala tiene", 40, true)
	password.text_submitted.connect(func(_t: String) -> void: _join())
	enter.add_child(UiKit.label("Contraseña", UiKit.SMALL, UiKit.ASH))
	enter.add_child(password)
	enter.add_child(UiKit.button("Entrar", _join))
	enter.add_child(UiKit.wrap_label("En la misma red también sirve la IP del anfitrión.", UiKit.SMALL, UiKit.ASH, FIELD.x))
	var make := _side(door, "Crear una sala")
	room_password = _field("Opcional", 40, true)
	make.add_child(UiKit.label("Contraseña", UiKit.SMALL, UiKit.ASH))
	make.add_child(room_password)
	make.add_child(UiKit.label("Jugadores", UiKit.SMALL, UiKit.ASH))
	make.add_child(UiKit.choice([[2, "Hasta 2"], [3, "Hasta 3"], [4, "Hasta 4"]], seats, func(v: Variant) -> void: seats = v))
	make.add_child(UiKit.button("Crear sala", func() -> void: Coop.create(room_password.text, seats)))
	make.add_child(UiKit.wrap_label("La sala es privada: solo entra quien tenga el código. En tu misma red alcanza la IP si no ponés contraseña. No hay que tocar el router.", UiKit.SMALL, UiKit.ASH, FIELD.x))

	inside = UiKit.vbox(12)
	col.add_child(inside)
	code_row = UiKit.hbox(16)
	code_label = UiKit.label("", UiKit.H2, UiKit.BONE)
	code_row.add_child(code_label)
	code_row.add_child(UiKit.button("Copiar código", _copy))
	lock_button = UiKit.button("", func() -> void: Coop.net.lock(not Coop.net.locked))
	code_row.add_child(lock_button)
	inside.add_child(code_row)
	people = UiKit.vbox(6)
	inside.add_child(people)
	duel_accept = UiKit.button("Aceptar desafío PvP",Coop.duel.respond.bind(true))
	inside.add_child(duel_accept)
	duel_decline = UiKit.button("Rechazar desafío",Coop.duel.respond.bind(false))
	inside.add_child(duel_decline)
	duel_giveup = UiKit.button("Rendirse en el duelo",Coop.duel.surrender)
	inside.add_child(duel_giveup)
	inside.add_child(UiKit.button("Abrir comercio",func() -> void: UiManager.open(&"intercambio",{"back":&"cooperativo"})))
	watch_button = UiKit.button("", func() -> void: Coop.net.watch(not Coop.net.viewing))
	inside.add_child(watch_button)
	go_button = UiKit.button("Ir con el anfitrión", _go)
	inside.add_child(go_button)
	messages = UiKit.wrap_label("", UiKit.SMALL, UiKit.BONE, 900)
	inside.add_child(messages)
	input = _field("Enter para enviar", 180)
	input.custom_minimum_size.x = 900
	input.text_submitted.connect(_send)
	inside.add_child(input)
	inside.add_child(UiKit.button("Marcar mi posición", _send.bind("/aqui")))
	leave = UiKit.button("", func() -> void: Coop.link.leave())
	col.add_child(leave)
	col.add_child(UiKit.wrap_label("El invitado ayuda en el mundo del anfitrión: enemigos, jefes y mazmorras a menos de 70 m. Lo que cae cuenta para las misiones del anfitrión, y cada uno recibe su experiencia y su botín.", UiKit.SMALL, UiKit.ASH, 900))
	for s: Signal in [Coop.net.changed, Coop.link.changed, Coop.rescue.changed, Coop.trade.changed, Coop.duel.changed]:
		if not s.is_connected(_refresh):
			s.connect(_refresh)
	if not Coop.net.message.is_connected(_chat):
		Coop.net.message.connect(_chat)
	_refresh()

func _side(parent: Control, text: String) -> VBoxContainer:
	var v := UiKit.vbox(8)
	parent.add_child(v)
	v.add_child(UiKit.title(text))
	return v

func _field(tip: String, limit: int, secret := false) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = tip
	e.max_length = limit
	e.secret = secret
	e.custom_minimum_size = FIELD
	return e

func _join() -> void:
	if not Coop.link.busy:
		Coop.enter(where.text, password.text)

func _go() -> void:
	UiManager.close_all()
	var why: String = await Coop.trip.go()
	if why != "":
		EventBus.toast.emit(why, &"mal")

func _copy() -> void:
	DisplayServer.clipboard_set(Invite.pretty(Coop.net.code))
	EventBus.toast.emit("Código copiado", &"info")

func _send(line: String) -> void:
	Coop.net.say(line)
	input.clear()

func _chat(_id: int, _line: String) -> void:
	_refresh()

func _refresh() -> void:
	var net: Node = Coop.net
	var host: bool = net.local_id == 1
	var full: bool = net.local_id != 0
	duel_accept.visible = int(Coop.duel.pending.get("to",0))==net.local_id and net.local_id!=0
	duel_decline.visible = duel_accept.visible
	duel_giveup.visible = Coop.duel.fighting(net.local_id)
	door.visible = not full and not Coop.link.busy
	inside.visible = full
	leave.visible = full or Coop.link.busy
	leave.text = "Cerrar la sala" if host else ("Salir de la sala" if full else "Cancelar")
	status.text = net.status if not full else "%s · %d de %d" % [net.status, net.members.size(), net.seats if host else 4]
	code_row.visible = host and net.code != ""
	code_label.text = Invite.pretty(net.code) if code_row.visible else ""
	lock_button.text = "Dejar entrar gente" if net.locked else "No dejar entrar a nadie más"
	watch_button.visible = net.local_id > 1
	go_button.visible = net.local_id > 1
	watch_button.text = "Volver a enemigos locales" if net.viewing else "Combatir juntos (hasta 70 m del anfitrión)"
	for old in people.get_children():
		people.remove_child(old)
		old.queue_free()
	for id: int in net.members:
		var d: Dictionary = net.members[id]
		var row := UiKit.hbox(14)
		people.add_child(row)
		row.add_child(UiKit.label("%s · %s · Nv. %d%s" % [d.name, d.hero, d.level, " · Anfitrión" if id == 1 else ""]))
		if id != net.local_id:
			if float(Coop.rescue.states.get(id,0.0))>0:
				row.add_child(UiKit.button("Reanimar (3 m)",func() -> void: Coop.rescue.start_revive(id)))
			else:
				row.add_child(UiKit.button("Comerciar",func() -> void:
					Coop.trade.invite(id)
					UiManager.open(&"intercambio",{"back":&"cooperativo"})))
		if id != net.local_id and Coop.duel.pair.is_empty():
			row.add_child(UiKit.button("Desafiar a duelo",Coop.duel.request.bind(id)))
		if host and id != 1:
			row.add_child(UiKit.button("Sacar", net.kick.bind(id)))
	if not Coop.duel.pending.is_empty():
		status.text += "\nDesafío PvP: %s → %s. Solo la persona desafiada puede aceptarlo." % [net.members.get(Coop.duel.pending.from,{}).get("name",""),net.members.get(Coop.duel.pending.to,{}).get("name","")]
	messages.text = "\n".join(Coop.history.slice(maxi(0, Coop.history.size() - 4)))
	messages.visible = messages.text != ""

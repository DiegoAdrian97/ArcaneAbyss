extends UiScreen

var address: LineEdit
var input: LineEdit
var status: Label
var messages: Label
var controls: HBoxContainer
var leave: Button
var watch_button: Button
var group: VBoxContainer

func _init() -> void:
	title = "Cooperativo · Prueba de conexión"
	dim = 0.85

func _fill() -> void:
	group = VBoxContainer.new()
	controls = HBoxContainer.new()
	messages = Label.new()
	status = Label.new()
	input = LineEdit.new()
	address = LineEdit.new()
	var col := UiKit.vbox(12)
	col.custom_minimum_size.x = 790
	body.add_child(col)
	col.add_child(UiKit.title("Grupo privado", UiKit.H2, UiKit.BONE))
	col.add_child(UiKit.wrap_label("Solo para redes de confianza. Podés observar enemigos cercanos sin atacarlos. Combate, misiones y botín siguen siendo locales.", UiKit.BODY))
	col.add_child(status)
	col.add_child(controls)
	address.placeholder_text = "IP del anfitrión"
	address.custom_minimum_size = Vector2(320,48)
	controls.add_child(address)
	controls.add_child(UiKit.button("Crear grupo", _start.bind(true),true))
	controls.add_child(UiKit.button("Unirme", _start.bind(false),true))
	col.add_child(group)
	group.add_child(messages)
	watch_button = UiKit.button("Observar",_watch,true)
	group.add_child(watch_button)
	input.placeholder_text = "Enter para enviar · /aqui para marcar tu ubicación"
	input.max_length = 180
	input.custom_minimum_size.y = 48
	input.text_submitted.connect(_send)
	group.add_child(input)
	group.add_child(UiKit.button("Marcar mi posición",_send.bind("/aqui"),true))
	leave = UiKit.button("Desconectar",_leave,true)
	col.add_child(leave)
	col.add_child(UiKit.button("Volver",close,true))
	if not Coop.net.changed.is_connected(_refresh):
		Coop.net.changed.connect(_refresh)
		Coop.net.message.connect(_chat)
	leave.visible = Coop.net.peer != null
	_refresh()

func _start(hosting: bool) -> void:
	Coop.begin(hosting,address.text)

func _watch() -> void:
	Coop.net.watch(not Coop.net.viewing)

func _leave() -> void:
	Coop.net.stop()

func _send(line: String) -> void:
	Coop.net.say(line)
	input.clear()

func _chat(_id: int,_line: String) -> void:
	_refresh()

func _refresh() -> void:
	leave.visible = Coop.net.peer != null
	watch_button.visible = Coop.net.local_id > 1
	watch_button.text = "Volver a enemigos locales" if Coop.net.viewing else "Observar enemigos del anfitrión · 40 m · sin combate"
	controls.visible = Coop.net.peer == null
	group.visible = Coop.net.local_id != 0
	status.text = "%s · %d/4" % [Coop.net.status,Coop.net.members.size()]
	for id: int in Coop.net.members:
		var d: Dictionary = Coop.net.members[id]
		status.text += "\n%s · %s · Nv. %d%s" % [d.name,d.hero,d.level," · Anfitrión" if id == 1 else ""]
	messages.text = "\n".join(Coop.history.slice(maxi(0,Coop.history.size()-4)))
	messages.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

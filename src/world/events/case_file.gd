extends Mission
## H01. Un muerto, cinco pruebas en el lugar, tres sospechosos con su versión y una acusación que cambia el final.

const PEOPLE: Array[Dictionary] = [
	{"name": "Galo, el tintorero", "body": &"aldeano", "face": &"kofi", "ink": "azul", "boots": "botas claveteadas", "hand": "zurdo", "smell": "humo",
		"says": "Estuve revolviendo las tinas hasta tarde. Pregúntenle a mis manos."},
	{"name": "Rosa, la copista", "body": &"aldeana", "face": &"amina", "ink": "azul", "boots": "alpargatas", "hand": "diestra", "smell": "lavanda",
		"says": "Me fui antes de que oscureciera. Él quedó contando papeles."},
	{"name": "Nuño, el carretero", "body": &"mercader_tobias", "face": &"tupac", "ink": "roja", "boots": "botas claveteadas", "hand": "diestro", "smell": "humo",
		"says": "Yo solo pasé con el carro. Ni frené."},
]
## [pista, título, texto con %s, atributo, desplazamiento]
const CLUES: Array = [
	["cuerpo", "El cuerpo", "Debajo de las uñas hay tinta %s. Peleó con quien lo mató.", "ink", Vector2(0, 0)],
	["huellas", "Huellas en el barro", "Las huellas que se alejan son de %s.", "boots", Vector2(7, 4)],
	["herida", "El cortaplumas", "El corte va de derecha a izquierda: quien lo usó es %s.", "hand", Vector2(-4, 5)],
	["trapo", "Un trapo tirado", "El trapo huele a %s.", "smell", Vector2(-8, -6)],
	["carta", "Una carta rota", "La firma falta, pero la letra está hecha con tinta %s.", "ink", Vector2(5, -8)],
]

var _people: Array[Spot] = []

static func culprit_of(seed_value: int) -> int:
	return posmod(seed_value, PEOPLE.size())

static func clue_text(i: int, culprit: int) -> String:
	return String(CLUES[i][2]) % PEOPLE[culprit][CLUES[i][3]]

## Sospechosos que encajan con las pistas leídas.
static func fits(culprit: int, read: Array) -> Array[int]:
	var out: Array[int] = []
	for s in PEOPLE.size():
		if read.all(func(i: int) -> bool: return PEOPLE[s][CLUES[i][3]] == PEOPLE[culprit][CLUES[i][3]]):
			out.append(s)
	return out

func site() -> Vector2:
	return Vector2(48, 180)

func _state() -> Dictionary:
	var d := Jobs.state()
	if not d.has(&"seed"):
		d[&"seed"] = randi() % 1000
		d[&"clues"] = []
		d[&"heard"] = []
	return d

func build() -> void:
	var body := Node3D.new()
	body.add_child(Props.box(Vector3(0.55, 0.22, 1.5), Color("4a3526"), Vector3(0, 0.12, 0)))
	body.add_child(Props.box(Vector3(0.28, 0.22, 0.28), Color("b98a6a"), Vector3(0, 0.14, -0.9)))
	body.add_child(Props.box(Vector3(0.7, 0.02, 0.5), Color("4d0d0d"), Vector3(0.3, 0.02, -0.4)))
	var models := [body, null, null, null, null]
	for i in CLUES.size():
		var art := models[i] as Node3D
		if art == null:
			art = Props.box(Vector3(0.45, 0.05, 0.35), [Color("2c2015"), Color("9aa0a6"), Color("7a6a55"), Color("d8ceb4")][i - 1], Vector3(0, 0.05, 0))
		var s := spot(ground(site() + CLUES[i][4]), "Examinar: " + String(CLUES[i][1]), _read.bind(i), art)
		sign_over(s, "?", 1.1)
	for n in PEOPLE.size():
		var who := PEOPLE[n]
		var at := ground(site() + Vector2(-10 + n * 10, 14))
		var s := spot(at, "Interrogar a " + String(who.name), _ask.bind(n))
		var actor := Passerby.new(who.body, {&"cara": who.face}, n)
		s.add_child(actor)
		actor.rest(1e9, &"idle", ground(site()))
		sign_over(s, String(who.name))
		_people.append(s)

func _read(i: int) -> void:
	var d := _state()
	var read: Array = d[&"clues"]
	if not read.has(i):
		read.append(i)
	say(String(CLUES[i][1]), clue_text(i, culprit_of(d[&"seed"])), 6.0)

func _ask(n: int) -> void:
	var d := _state()
	var heard: Array = d[&"heard"]
	var who := PEOPLE[n]
	if heard.has(n) and ready_to_accuse(d):
		if int(d.get(&"sure", -1)) != n:
			d[&"sure"] = n
			say("Vos", "Vas a acusar a %s. Usá de nuevo para confirmarlo." % who.name, 5.0)
			return
		accuse(n)
		return
	if not heard.has(n):
		heard.append(n)
	say(String(who.name), "%s Uso tinta %s, calzo %s, soy %s y me queda olor a %s." % [who.says, who.ink, who.boots, who.hand, who.smell], 9.0)

static func ready_to_accuse(d: Dictionary) -> bool:
	return (d[&"clues"] as Array).size() >= 4 and (d[&"heard"] as Array).size() >= PEOPLE.size()

func accuse(n: int) -> void:
	var guilty := culprit_of(_state()[&"seed"])
	var right := n == guilty
	GameSession.set_flag(&"caso_acertado", right)
	GameSession.set_flag(&"caso_preso", String(PEOPLE[n].name))
	if right:
		say("Cabo Inés", "%s confesó. El escribano había descubierto sus cuentas. Buen ojo." % PEOPLE[n].name, 8.0)
		Jobs.complete(200)
	else:
		say("Cabo Inés", "Preso %s. Esta noche apareció otra carta: era %s, y ya cruzó la frontera." % [PEOPLE[n].name, PEOPLE[guilty].name], 9.0)
		GameSession.add_resource(&"oro", 60)
		GameSession.set_flag(&"hecho_0", true)
		Factions._favor("Liga", -4)
		Jobs.abandon()
		EventBus.toast.emit("Acusaste a un inocente · 60 de oro", &"mal")

func tick(_delta: float, _p: Player) -> void:
	var d := _state()
	var n: int = (d[&"clues"] as Array).size()
	var h: int = (d[&"heard"] as Array).size()
	target = ground(site())
	objective = "Acusá al culpable: hablale dos veces" if ready_to_accuse(d) else "Pruebas %d/4 · Testimonios %d/3" % [mini(n, 4), h]

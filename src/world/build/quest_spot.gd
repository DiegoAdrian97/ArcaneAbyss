class_name QuestSpot
extends Interactable
## Quest "interact" target: usable only while some active quest waits for it (07_ids_mundo rule 2).

@export_enum("fractura", "runa", "herramientas", "luz", "altar", "espada", "fisura", "mastil", "tumba", "lapida", "carga",
	"inscripcion", "faro", "alarma", "badajo", "guarida", "corazon", "torno", "barril", "vela", "polvora", "detonador", "lente", "lista",
	"frascos", "engranaje", "muestra", "estandarte", "papeles", "telescopio", "huella", "pluma", "corral", "nido", "jaula", "caballo", "grifo") var look: String = "runa"
@export var tutorial: StringName ## notifies this tutorial_action too

const PROMPTS := {"fractura": "Tocar la fractura", "runa": "Tomar la runa", "herramientas": "Recoger las herramientas",
	"luz": "Apagar la luz", "altar": "Tocar el altar", "espada": "Recoger equipo de clase", "fisura": "Coser la fisura",
	"mastil": "Tocar el mástil", "tumba": "Cerrar la tumba", "lapida": "Leer la lápida", "carga": "Recuperar la carga",
	"inscripcion": "Leer la inscripción", "faro": "Encender el faro", "alarma": "Tocar la alarma", "badajo": "Sacar el badajo",
	"guarida": "Revisar la guarida", "corazon": "Apagar el corazón", "torno": "Montar el engranaje",
	"barril": "Recuperar el barril", "vela": "Encender la vela", "polvora": "Colocar la pólvora", "detonador": "Volar el derrumbe",
	"lente": "Girar la lente", "lista": "Tomar la lista", "frascos": "Decomisar los frascos", "engranaje": "Tomar el engranaje",
	"muestra": "Juntar una muestra", "estandarte": "Bajar el estandarte", "papeles": "Recoger los papeles", "telescopio": "Mirar por el telescopio",
	"huella": "Mirar la huella", "pluma": "Levantar la pluma", "corral": "Arreglar el corral", "nido": "Cuidar el nido",
	"jaula": "Abrir la jaula", "caballo": "Acercar la mano", "grifo": "Ofrecer la mano"}
## Lo que se lleva puesto: suena a bolsillo.
const PICKED := ["pluma", "herramientas", "espada", "carga", "badajo", "barril", "lista", "frascos", "engranaje", "papeles", "muestra"]
## Lo que desaparece al usarlo; el resto queda en el lugar.
const GONE := ["huella", "pluma", "caballo", "grifo", "espada", "herramientas", "luz", "runa", "fisura", "carga", "badajo", "corazon", "barril", "lista", "frascos", "engranaje", "papeles", "muestra", "estandarte"]
## Lo que recién aparece encendido o puesto al usarlo.
const LIGHTS_UP := ["corral", "faro", "mastil", "vela", "polvora", "lente", "torno"]

## El animal que espera ahí: al usarlo queda suelto y ya es tuyo.
const ANIMALS := {"caballo": &"caballo", "jaula": &"pantera", "grifo": &"grifo"}

var _visual: Node3D
var _animal: MountLook
var _flight: FlightIn ## el grifo llega volando cuando el nido quedó a salvo
var _waiting := false ## ya se miró una vez: lo que cambie de acá en más pasa delante tuyo
var _lit: Node3D ## Lo que se enciende (faro, mástil) o se apaga (tumba) al usarlo.
var _dressed := "-"


func _setup() -> void:
	prompt = PROMPTS[look]
	use_sound = &"recoger" if look in PICKED else (&"cofre_abrir" if look in ["tumba", "guarida"] else &"runa_nueva")
	use_size = Vector3(0.8, 0.45, 1.2) if look == "espada" else Vector3(1.4, 1.8, 1.4)
	_visual = Node3D.new()
	add_child(_visual)
	match look:
		"fractura":
			for i in 5:
				var s := Props.box(Vector3(0.09, 1.0 - i * 0.12, 0.09), Color(0.95, 0.2, 0.8), Vector3((i % 2) * 0.22 - 0.1, 0.7 + i * 0.38, 0), 5.0)
				s.rotation.z = 0.5 if i % 2 == 0 else -0.6
				_visual.add_child(s)
			_visual.add_child(Props.light(Color(0.9, 0.2, 0.8), 2.5, 10.0, Vector3(0, 1.6, 0)))
		"herramientas":
			_visual.add_child(LootLook.kit("caja_herramientas"))
			_visual.add_child(Props.light(Color(1.0, 0.75, 0.4), 0.8, 4.0, Vector3(0, 1.0, 0)))
		"espada":
			_lay_weapon()
		"fisura":
			_crystals(Color(0.95, 0.2, 0.8))
			_visual.add_child(Props.light(Color(0.9, 0.2, 0.8), 2.4, 9.0, Vector3(0, 1.2, 0)))
			_visual.add_child(LootDrop.beam(Color(0.9, 0.18, 0.75), 14.0, 1.6))
		"corazon":
			_crystals(Color(1.0, 0.25, 0.2))
			_visual.add_child(Props.light(Color(1.0, 0.3, 0.15), 3.0, 12.0, Vector3(0, 1.4, 0)))
		"mastil":
			Props.part(_visual, Props.drum(0.05, 0.09, 4.2), "hierro", Vector3(0, 2.1, 0))
			Props.part(_visual, Props.drum(0.3, 0.38, 0.35), "piedra_tallada", Vector3(0, 0.17, 0))
			Props.part(_visual, Props.ball(0.16), "bronce", Vector3(0, 4.2, 0))
			_visual.add_child(Props.solid(Vector3(0.3, 4.0, 0.3)))
			_glow(Color(0.6, 0.55, 1.0), 4.2)
		"faro":
			_visual.add_child(_model("brasero"))
			_visual.add_child(Props.solid(Vector3(0.8, 1.3, 0.8)))
			_glow(Color(1.0, 0.55, 0.2), 1.35)
			for i in 6:
				VfxElements.flame(_lit, &"fuego", Vector3(cos(i * 1.05), -0.05, sin(i * 1.05)) * 0.16, Vector3.UP, 0.16, 0.7 + 0.12 * (i % 3), 2.0)
		"tumba", "lapida":
			_visual.add_child(_model("tumba_a" if look == "tumba" else "tumba_b"))
			_visual.add_child(Props.solid(Vector3(1.0, 1.0, 0.5)))
			_glow(Color(0.55, 0.2, 1.0), 0.9)
		"carga":
			_visual.add_child(_model("caja"))
			var sack := LootLook.kit("bolsa_oro")
			sack.position = Vector3(0.55, 0, 0.3)
			_visual.add_child(sack)
		"inscripcion":
			_visual.add_child(_model("menhir"))
			_visual.add_child(Props.solid(Vector3(0.8, 2.0, 0.8)))
			_glow(Color(0.35, 0.75, 1.0), 1.5)
		"alarma", "badajo":
			for x: float in [-0.75, 0.75]:
				Props.part(_visual, Props.drum(0.08, 0.1, 2.5), "madera_viga", Vector3(x, 1.25, 0))
			Props.part(_visual, Props.drum(0.08, 0.08, 1.9), "madera_viga", Vector3(0, 2.45, 0), Vector3(0, 0, PI / 2.0))
			Props.part(_visual, Props.drum(0.14, 0.34, 0.55), "bronce", Vector3(0, 2.05, 0))
			_visual.add_child(Props.solid(Vector3(1.7, 2.4, 0.3)))
		"torno": # el malacate del ascensor, al que le falta la rueda grande
			for x: float in [-0.7, 0.7]:
				Props.part(_visual, Props.drum(0.1, 0.12, 1.7), "madera_viga", Vector3(x, 0.85, 0))
			Props.part(_visual, Props.drum(0.28, 0.28, 1.3), "hierro", Vector3(0, 1.35, 0), Vector3(0, 0, PI / 2.0))
			_visual.add_child(Props.solid(Vector3(1.7, 1.7, 0.6)))
			_glow(Color(1.0, 0.7, 0.35), 1.35)
			var wheel := LootLook.kit("engranaje")
			wheel.scale = Vector3.ONE * 3.2
			wheel.position = Vector3(0.95, -0.6, 0)
			_lit.add_child(wheel)
		"barril":
			_visual.add_child(_model("barril"))
			_visual.add_child(Props.light(Color(1.0, 0.75, 0.4), 0.8, 4.0, Vector3(0, 1.3, 0)))
		"vela":
			_visual.add_child(_model("tumba_a"))
			_visual.add_child(Props.solid(Vector3(1.0, 1.0, 0.5)))
			_glow(Color(1.0, 0.72, 0.4), 0.1)
			var candles := _model("velas")
			candles.position = Vector3(0, 0, -0.6)
			_lit.add_child(candles)
		"polvora":
			Props.part(_visual, Props.drum(0.5, 0.55, 0.06), "piedra_tallada", Vector3(0, 0.03, 0))
			_glow(Color(1.0, 0.45, 0.2), 0.0)
			_lit.add_child(_model("barril"))
		"detonador":
			_visual.add_child(_model("caja"))
			Props.part(_visual, Props.drum(0.03, 0.03, 0.7), "hierro", Vector3(0, 1.05, 0))
			Props.part(_visual, Props.drum(0.03, 0.03, 0.6), "madera_viga", Vector3(0, 1.4, 0), Vector3(0, 0, PI / 2.0))
		"lente":
			Props.part(_visual, Props.drum(0.35, 0.45, 0.4), "piedra_tallada", Vector3(0, 0.2, 0))
			Props.part(_visual, Props.drum(0.05, 0.08, 1.3), "bronce", Vector3(0, 1.0, 0))
			Props.part(_visual, Props.drum(0.5, 0.5, 0.1), "vidrio_luz", Vector3(0, 1.95, 0), Vector3(PI / 2.0, 0, 0))
			_visual.add_child(Props.solid(Vector3(0.8, 2.2, 0.8)))
			_glow(Color(0.7, 0.55, 1.0), 1.95)
			_lit.add_child(LootDrop.beam(Color(0.6, 0.4, 1.0), 16.0, 1.0))
		"lista", "papeles":
			_visual.add_child(_model("caja"))
			for i in 3:
				var roll := LootLook.kit("rollo")
				roll.position = Vector3(-0.2 + i * 0.2, 0.8, 0.05 * i)
				roll.rotation.y = i * 0.5
				_visual.add_child(roll)
			_visual.add_child(Props.light(Color(1.0, 0.85, 0.6), 0.8, 4.0, Vector3(0, 1.4, 0)))
		"frascos":
			_visual.add_child(_model("caja"))
			for i in 4:
				var vial := LootLook.kit("frasco")
				vial.position = Vector3(-0.2 + (i % 2) * 0.4, 0.8, -0.18 + (i / 2) * 0.36)
				_visual.add_child(vial)
			_visual.add_child(Props.light(Color(0.75, 0.35, 1.0), 1.0, 5.0, Vector3(0, 1.4, 0)))
		"engranaje":
			var gear := LootLook.kit("engranaje")
			gear.scale = Vector3.ONE * 3.0
			_visual.add_child(gear)
			_visual.add_child(Props.light(Color(1.0, 0.75, 0.4), 1.0, 5.0, Vector3(0, 1.2, 0)))
		"muestra":
			var vial := LootLook.kit("frasco")
			vial.scale = Vector3.ONE * 2.2
			_visual.add_child(vial)
			_visual.add_child(Props.light(Color(0.9, 0.3, 0.9), 1.2, 5.0, Vector3(0, 1.0, 0)))
		"estandarte":
			_visual.add_child(_model("estandarte"))
			_visual.add_child(Props.light(Color(1.0, 0.3, 0.2), 1.2, 7.0, Vector3(0, 2.0, 0)))
		"telescopio":
			Props.part(_visual, Props.drum(0.5, 0.7, 0.7), "piedra_tallada", Vector3(0, 0.35, 0))
			Props.part(_visual, Props.drum(0.1, 0.14, 1.0), "bronce", Vector3(0, 1.2, 0))
			Props.part(_visual, Props.drum(0.3, 0.18, 2.6), "bronce", Vector3(0, 2.0, -0.3), Vector3(-0.95, 0, 0))
			_visual.add_child(Props.solid(Vector3(1.0, 2.0, 1.0)))
			_glow(Color(0.75, 0.5, 1.0), 2.6)
		"huella":
			for i in 4:
				var mark := Props.drum(0.09, 0.11, 0.02)
				Props.part(_visual, mark, "corteza_muerta", Vector3(-0.16 + (i % 2) * 0.32, 0.03, -0.5 + i * 0.34))
			_visual.add_child(Props.light(Color(0.75, 0.85, 1.0), 0.9, 4.0, Vector3(0, 0.7, 0)))
		"pluma":
			for i in 3: # el cañón y las dos barbas
				var vane := Props.drum(0.0, [0.012, 0.075, 0.075][i], 0.85)
				Props.part(_visual, vane, "bronce" if i == 0 else "paja", Vector3([0.0, 0.035, -0.035][i], 0.55, 0), Vector3(0.25, 0, 0.35))
			_visual.add_child(Props.light(Color(1.0, 0.8, 0.4), 1.4, 6.0, Vector3(0, 0.9, 0)))
		"corral":
			for i in 2:
				_visual.add_child(_plank(Vector3(-0.9 + i * 1.8, 0.55, 0), Vector3(0.12, 1.1, 0.12), 0.0))
			_visual.add_child(_plank(Vector3(-0.4, 0.2, 0.25), Vector3(1.7, 0.12, 0.05), 0.22))
			_lit = Node3D.new()
			for y: float in [0.45, 0.85]:
				_lit.add_child(_plank(Vector3(0, y, 0), Vector3(2.0, 0.13, 0.05), 0.0))
			_visual.add_child(_lit)
			_visual.add_child(Props.solid(Vector3(1.9, 1.1, 0.2)))
		"nido":
			for i in 26:
				var a := i * 2.4
				var twig := _plank(Vector3(cos(a) * 1.7, 0.18 + (i % 4) * 0.14, sin(a) * 1.7), Vector3(1.5, 0.08, 0.08), sin(a * 3.0) * 0.3)
				twig.rotation.y = -a + PI / 2.0 + 0.3 * ((i % 3) - 1)
				_visual.add_child(twig)
			for i in 2:
				Props.part(_visual, Props.ball(0.24), "marmol", Vector3(-0.3 + i * 0.6, 0.28, 0.1))
			_glow(Color(1.0, 0.8, 0.45), 1.0)
		"jaula":
			for i in 14:
				var a := TAU * i / 14.0
				Props.part(_visual, Props.drum(0.03, 0.03, 2.1), "hierro", Vector3(cos(a) * 1.9, 1.05, sin(a) * 1.9))
			for y: float in [0.08, 2.1]:
				var hoop := TorusMesh.new()
				hoop.inner_radius = 1.84
				hoop.outer_radius = 1.96
				Props.part(_visual, hoop, "hierro", Vector3(0, y, 0))
			_visual.add_child(Props.light(Color(0.6, 0.9, 0.5), 1.2, 6.0, Vector3(0, 1.4, 0)))
			use_size = Vector3(4.2, 2.2, 4.2)
		"caballo", "grifo":
			use_size = Vector3(1.6, 2.0, 2.6)
			_visual.add_child(Props.light(Color(1.0, 0.85, 0.6), 1.0, 7.0, Vector3(0, 2.4, 0)))
		"guarida":
			for q: Array in [["huesos", Vector3.ZERO, 1.0], ["calaveras", Vector3(0.7, 0, 0.4), 1.0]]:
				var pile := _model(q[0])
				pile.position = q[1]
				_visual.add_child(pile)
			_glow(Color(1.0, 0.35, 0.3), 0.6)
			var prize := LootLook.kit("fragmento_runa")
			prize.position = Vector3(0, -0.15, 0)
			prize.scale = Vector3.ONE * 1.6
			_lit.add_child(prize)
		_:
			var color := Color(0.4, 0.8, 1.0) if look != "luz" else Color(0.45, 1.0, 0.75)
			var gem := LootLook.kit("esencia" if look == "luz" else "fragmento_runa")
			gem.position.y = 1.0
			gem.scale = Vector3.ONE * 2.0
			gem.rotation_degrees = Vector3(65, 0, 20)
			_visual.add_child(gem)
			_visual.add_child(Props.light(color, 1.2, 6.0, Vector3(0, 1.3, 0)))
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated, EventBus.quest_completed]:
		s.connect(func(_id: StringName) -> void: _refresh())
	_refresh()


## El arma de la clase, acostada sobre la mesa (el nodo está apoyado en la tabla, con Z a lo largo).
func _lay_weapon() -> void:
	var role := GameSession.character.hero_class
	if _visual.get_child_count() > 0 and _dressed == role:
		return
	_dressed = role
	for old in _visual.get_children():
		_visual.remove_child(old)
		old.queue_free()
	var id: StringName = LootService.PREFERRED.get(role, &"espada_oxidada")
	var path := (Database.get_def(&"item", id) as ItemDefinition).model_path
	for i in (2 if role == "Asesino" else 1):
		var weapon := LootLook._lying(path)
		weapon.rotation.y = PI / 2.0
		weapon.position = Vector3(-0.16 * i, 0, 0.08 * i)
		_visual.add_child(weapon)


func _model(kit_name: String) -> Node3D:
	var n := Props.model(kit_name, Vector3(0.8, 1.0, 0.8), Color(0.4, 0.38, 0.36))
	MaterialLibrary.apply(n)
	return n


func _glow(color: Color, y: float) -> void:
	_lit = Node3D.new()
	_lit.position.y = y
	_lit.add_child(Props.light(color, 2.0, 9.0, Vector3(0, 0.3, 0)))
	_visual.add_child(_lit)


## Un puñado de cristales que rompen el suelo.
func _crystals(color: Color) -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = color.darkened(0.55)
	skin.roughness = 0.12
	skin.emission_enabled = true
	skin.emission = color
	skin.emission_energy_multiplier = 0.35
	for q: Array in [["cristal_a", Vector3.ZERO, 1.0, 0.0], ["cristal_b", Vector3(0.6, 0, 0.35), 0.7, 1.3], ["cristal_c", Vector3(-0.55, 0, 0.3), 0.75, 2.6]]:
		var c := Props.model(q[0], Vector3(0.4, 1.4, 0.4), color)
		c.position = q[1]
		c.scale = Vector3.ONE * q[2]
		c.rotation.y = q[3]
		for m: Node in c.find_children("*", "MeshInstance3D", true, false):
			(m as MeshInstance3D).material_override = skin
		_visual.add_child(c)


func _plank(at: Vector3, size: Vector3, roll: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = MaterialLibrary.get_material(&"madera_tabla")
	mi.mesh = box
	mi.position = at
	mi.rotation.z = roll
	return mi


func _refresh() -> void:
	var target := quest_id if quest_id != &"" else uid
	var wanted := false
	var soon := false
	for q: StringName in QuestService.active_quests():
		if ANIMALS.has(look): # el animal ya está ahí mientras se despeja el lugar
			var steps: Array = (Database.get_def(&"quest", q) as QuestDefinition).steps
			soon = soon or steps.slice(int(GameSession.character.quests[q][&"step"])).any(func(s: QuestStep) -> bool: return s.target == target)
		var step := QuestService.current_step(q)
		if step != null and (step.target == target or (tutorial != &"" and step.target == tutorial)):
			wanted = true
	if look == "espada": # se puede tomar apenas te levantás, y eso también cuenta
		wanted = QuestService.state(&"m1_despertar") == &"activa" and not GameSession.flag(&"m1_espada", false)
		_lay_weapon()
	enabled = wanted and not is_done()
	# Sword, tools and lights disappear once taken; rift and runes stay, dimmed.
	_visual.visible = not (is_done() and look in GONE) and (look != "espada" or wanted)
	# El animal se carga recién cuando alguien lo busca.
	if ANIMALS.has(look):
		soon = (wanted if look == "grifo" else soon) and not is_done() # el grifo no está hasta que toca
		if soon and _animal == null:
			_animal = MountLook.make(ANIMALS[look])
			_visual.add_child(_animal)
			_animal.loop(&"idle")
			if look == "grifo" and _waiting:
				_arrive()
		if look != "jaula":
			_visual.visible = soon
	_waiting = true
	if _flight != null:
		enabled = false
	if _lit:
		_lit.visible = is_done() if look in LIGHTS_UP else not is_done()


func _arrive() -> void:
	var p := GameSession.player as Player
	if not is_instance_valid(p):
		return
	_animal.top_level = true
	_flight = FlightIn.new(FlightIn.start_for(global_position, p.look_yaw, 70.0), global_position, global_rotation.y)
	_animal.global_transform = Transform3D(Basis.IDENTITY, _flight.from)
	AudioService.play(&"montura_grifo", p.global_position)


func _process(delta: float) -> void:
	if _flight == null:
		return
	if not is_instance_valid(_animal):
		_flight = null
		return
	var beat := int(_flight.t * 7.0)
	_animal.global_transform = _flight.step(delta)
	_animal.loop(_flight.clip(), _flight.clip_speed())
	if int(_flight.t * 7.0) != beat and _flight.clip() == &"fly":
		AudioService.play(&"aleteo", _animal.global_position)
	if _flight.done():
		_flight = null
		_animal.top_level = false
		_animal.transform = Transform3D.IDENTITY
		_animal.once(&"land")
		AudioService.play(&"aterrizaje", global_position)
		_refresh()


func _use(_player: Node) -> bool:
	if is_done():
		return false
	mark_done()
	if tutorial != &"":
		QuestService.notify(&"tutorial_action", tutorial)
	vfx(Color(0.7, 0.6, 1.0), 30, 1.1)
	if ANIMALS.has(look) and is_instance_valid(_animal):
		_visual.remove_child(_animal)
		(_player as Player).riding.adopt(ANIMALS[look], _animal, global_position, global_rotation.y)
		_animal = null
	_refresh.call_deferred()
	return true

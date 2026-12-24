class_name QuestSpot
extends Interactable
## Quest "interact" target: usable only while some active quest waits for it (07_ids_mundo rule 2).

@export_enum("fractura", "runa", "herramientas", "luz", "altar", "espada", "fisura", "mastil", "tumba", "lapida", "carga",
	"inscripcion", "faro", "alarma", "badajo", "guarida", "corazon") var look: String = "runa"
@export var tutorial: StringName ## notifies this tutorial_action too

const PROMPTS := {"fractura": "Tocar la fractura", "runa": "Tomar la runa", "herramientas": "Recoger las herramientas",
	"luz": "Apagar la luz", "altar": "Tocar el altar", "espada": "Agarrar la espada", "fisura": "Coser la fisura",
	"mastil": "Tocar el mástil", "tumba": "Cerrar la tumba", "lapida": "Leer la lápida", "carga": "Recuperar la carga",
	"inscripcion": "Leer la inscripción", "faro": "Encender el faro", "alarma": "Tocar la alarma", "badajo": "Sacar el badajo",
	"guarida": "Revisar la guarida", "corazon": "Apagar el corazón"}
## Lo que se lleva puesto: suena a bolsillo.
const PICKED := ["herramientas", "espada", "carga", "badajo"]
## Lo que desaparece al usarlo; el resto queda en el lugar.
const GONE := ["espada", "herramientas", "luz", "runa", "fisura", "carga", "badajo", "corazon"]

var _visual: Node3D
var _lit: Node3D ## Lo que se enciende (faro, mástil) o se apaga (tumba) al usarlo.


func _setup() -> void:
	prompt = PROMPTS[look]
	use_sound = &"recoger" if look in PICKED else (&"cofre_abrir" if look in ["tumba", "guarida"] else &"runa_nueva")
	use_size = Vector3(1.4, 1.8, 1.4)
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
			_visual.add_child(Props.box(Vector3(0.9, 0.8, 0.6), Color(0.28, 0.2, 0.13), Vector3(0, 0.4, 0)))
			_visual.add_child(Props.box(Vector3(0.75, 0.04, 0.09), Color(0.55, 0.57, 0.6), Vector3(0.05, 0.84, 0)))
			_visual.add_child(Props.box(Vector3(0.05, 0.06, 0.3), Color(0.4, 0.3, 0.18), Vector3(-0.25, 0.85, 0)))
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


func _refresh() -> void:
	var target := quest_id if quest_id != &"" else uid
	var wanted := false
	for q: StringName in QuestService.active_quests():
		var step := QuestService.current_step(q)
		if step != null and (step.target == target or (tutorial != &"" and step.target == tutorial)):
			wanted = true
	enabled = wanted and not is_done()
	# Sword, tools and lights disappear once taken; rift and runes stay, dimmed.
	_visual.visible = not (is_done() and look in GONE)
	if _lit:
		_lit.visible = is_done() if look in ["faro", "mastil"] else not is_done()


func _use(_player: Node) -> bool:
	if is_done():
		return false
	mark_done()
	if tutorial != &"":
		QuestService.notify(&"tutorial_action", tutorial)
	vfx(Color(0.7, 0.6, 1.0), 30, 1.1)
	_refresh.call_deferred()
	return true

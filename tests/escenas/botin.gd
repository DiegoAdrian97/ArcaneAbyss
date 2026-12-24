extends Node3D
## Todo lo que puede caer al suelo, en fila, con la forma que toma en el juego. tanda: 0 recursos y varios, 1 ropa, 2 armas.
@export var tanda := 0
const LOTES := [["r:oro:5", "r:oro:60", "r:madera:3", "r:mineral:4", "r:esencia:2", "r:hierba:3", "r:fragmento_runa:1", "pocion_vida", "pocion_mana_grande", "elixir_furia", "antidoto", "colmillo_curvo", "piel_acechador", "pieza_ascensor", "sello_quebrado", "tablas", "sillar", "grimorio", "polvo_oseo", "herramientas_bram", "anillo_plata"],
	["placas_cabeza_1", "placas_torso_1", "placas_manos_0", "placas_piernas_0", "placas_botas_0", "amuleto_plata", "anillo_cobre", "cuero_cabeza_1", "cuero_torso_1", "cuero_manos_0", "cuero_piernas_0", "cuero_botas_0", "amuleto_ambar", "velo_espectral", "tunica_cabeza_1", "tunica_torso_1", "tunica_manos_0", "tunica_piernas_0", "tunica_botas_0", "capucha_viajero", "orbe"],
	["espada_hierro", "espada_oxidada", "espada_acero", "espada_runica", "espada_ceniza", "espada_abismo", "arco_caza", "arco_tejo", "baston_aprendiz", "baston_glacial", "varita_cristal", "varita_roble", "escudo_madera", "escudo_hierro"]]

func _ready() -> void:
	MaterialLibrary.init_globals()
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.2, 0.22, 0.26)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.62, 0.7)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.light_energy = 1.8
	sun.shadow_enabled = true
	add_child(sun)
	var ground := Props.solid(Vector3(40, 0.2, 40))
	ground.position.y = -0.2
	var mi := MeshInstance3D.new()
	mi.mesh = PlaneMesh.new()
	(mi.mesh as PlaneMesh).size = Vector2(40, 40)
	mi.material_override = MaterialLibrary.get_material(&"adoquin")
	mi.position.y = 0.2
	ground.add_child(mi)
	add_child(ground)
	var lote: Array = LOTES[tanda]
	var wide := 7
	var gap := 1.3 if tanda == 2 else 0.8
	for i in lote.size():
		var id := String(lote[i])
		var d: LootDrop
		if id.begins_with("r:"):
			d = LootDrop.of_resource(StringName(id.get_slice(":", 1)), int(id.get_slice(":", 2)))
		else:
			d = LootDrop.of_item(LootService.make_item(StringName(id), 1))
		d.uid = StringName("prueba:%d" % i)
		LootDrop.spawn(self, Vector3((i % wide - 3) * gap, 0, (i / wide - 1) * gap * 1.05), d, false)
	var cam := Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 4.2, 5.2) * (gap / 0.95), Vector3(0, 0, 0.1))
	cam.make_current()

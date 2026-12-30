class_name NucleoHechizo
extends Interactable
## El hechizo sin voz, donde cayó el Primer Arcanista: tocarlo abre la decisión final (m13).

func _setup() -> void:
	uid = &"nucleo_hechizo"
	prompt = "Tocar el núcleo"
	use_sound = &"runa_nueva"
	use_size = Vector3(1.6, 2.4, 1.6)
	var shard := Props.material(Color(1.0, 0.25, 0.75), 5.0)
	for i in 7:
		var a := TAU * i / 7.0
		var s := Props.add_mesh(self, "cristal_fractura", Vector3(cos(a) * 0.5, 0.9 + (i % 3) * 0.35, sin(a) * 0.5), Vector3(0.3 * sin(a), a, 0.3), Vector3.ONE * 1.1)
		s.material_override = shard
	add_child(Props.light(Color(1.0, 0.3, 0.8), 3.0, 14.0, Vector3(0, 1.6, 0)))


func _use(_player: Node) -> bool:
	EventBus.dialogue_requested.emit(&"", &"decision_final")
	return true

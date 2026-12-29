extends Interactable
## Sílaba que levanta: te deja en el islote de arriba (o de vuelta abajo).

@export var destino := Vector3.ZERO ## local al grupo (igual a la región)
@export var titulo := "Sílaba que levanta"

func _setup() -> void:
	prompt = titulo
	use_sound = &"portal_abrir"
	use_size = Vector3(1.8, 2.2, 1.8)
	for i in 3:
		var ring := MeshInstance3D.new()
		ring.mesh = Props.mesh("aro_salto")
		ring.position.y = 0.08 + i * 0.7
		ring.rotation.y = i * 1.9
		ring.scale = Vector3.ONE * (1.0 - i * 0.22)
		add_child(ring)


func _use(player: Node) -> bool:
	var p := player as Player
	if p == null:
		return false
	vfx(Color(0.4, 0.65, 1.0), 30, 1.0)
	p.place(Transform3D(p.global_basis, (get_parent() as Node3D).to_global(destino)))
	p.velocity = Vector3.ZERO
	return true

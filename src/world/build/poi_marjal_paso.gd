extends Node3D
## El paso a la Ciudad, caminando. Mientras la Orden no dé permiso, la reja avisa por qué no se pasa.

const AVISO := "La Orden cerró el camino del Marjal. Sin permiso no pasa nadie."


func _ready() -> void:
	var cerca := Area3D.new()
	cerca.collision_layer = 0
	cerca.collision_mask = 1 << 1
	cerca.add_child(Props.shape(Vector3(9, 4, 16), Vector3(18, 2, 0))) # a los dos lados de la reja (x = 250)
	cerca.body_entered.connect(func(b: Node3D) -> void:
		if b is Player and not bool(GameSession.flag(&"puerta_oeste", false)):
			EventBus.toast.emit(AVISO, &"info"))
	add_child(cerca)

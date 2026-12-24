class_name NpcSeat
extends Node3D
## Una silla de verdad por vecino y por punto donde su rutina dice sentarse: nadie se sienta en el aire.

## La animación de sentarse lleva la cadera hacia atrás: el vecino se para un poco delante de la silla.
const FORWARD := Vector3(0, 0, -0.92)

## Lugar propio (x, z, hacia dónde mira x, z) cuando el punto no sirve de asiento; `true` = la silla ya está en el mapa.
const PLACES := {
	&"taberna_mesa": [[-9.35, 153.3, -8.0, 153.3, true], [-6.65, 153.9, -8.0, 153.9, true], [-4.0, 148.65, -4.0, 150.0, true]],
	&"taberna_barra": [[-6.9, 160.6, -20.0, 150.0, false]],
}

## La silla de este vecino en ese punto, o null si el punto no está en el mapa.
static func take(at: Node3D) -> NpcSeat:
	if at == null:
		return null
	var used := at.get_children().filter(func(n: Node) -> bool: return n is NpcSeat).size()
	var seat := NpcSeat.new()
	at.add_child(seat)
	seat.add_to_group(&"asientos")
	var places: Array = PLACES.get(at.name, [])
	if used < places.size():
		var p: Array = places[used]
		seat.global_position = Vector3(p[0], at.global_position.y, p[1])
		seat.look_at(Vector3(p[2], at.global_position.y, p[3]))
		if p[4]:
			seat._settle()
			return seat
	elif at.name == &"casa_ysra_cama": # al costado, para no pisar donde se para a cuidarte
		seat.position = Vector3(0.0, 0.0, 0.95)
	else:
		seat.position = Vector3(1.2 * used, 0.0, 0.0)
	seat._settle()
	var chair := Props.model("silla", Vector3(0.5, 0.5, 0.5), Color(0.35, 0.24, 0.15))
	MaterialLibrary.apply(chair)
	seat.add_child(chair)
	seat.add_child(Props.solid(Vector3(0.5, 0.9, 0.5)))
	return seat

## Dónde van los pies del vecino para quedar sentado encima.
func stand() -> Vector3:
	return to_global(FORWARD)

func _settle() -> void:
	var y := World.ground_y(global_position)
	if absf(y - global_position.y) < 2.0:
		global_position.y = y

## Los vecinos no se traban con sus propias sillas.
func ignore(body: PhysicsBody3D) -> void:
	for n: Node in find_children("*", "PhysicsBody3D", true, false):
		body.add_collision_exception_with(n)

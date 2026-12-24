class_name RoomCatalog
## Datos puros de cada plantilla (huella, alto, bocas). La composición está en build/crypt_rooms.gd.
## Boca: [x_celda, z_celda, dir(0 N,1 E,2 S,3 O), nivel]

const PATH := "res://scenes/rooms/cripta/%s.tscn"

const ROOMS := {
	&"entrada": {"size": Vector2i(3, 3), "h": 7.0, "role": &"entrada", "sockets": [[1, 0, 0, 0], [0, 1, 3, 0], [2, 1, 1, 0]]},
	&"combate_s1": {"size": Vector2i(3, 3), "h": 5.0, "role": &"combate_s", "sockets": [[1, 2, 2, 0], [1, 0, 0, 0], [2, 0, 1, 0], [0, 1, 3, 0]]},
	&"combate_s2": {"size": Vector2i(3, 3), "h": 5.0, "role": &"combate_s", "sockets": [[0, 2, 2, 0], [2, 0, 0, 0], [2, 2, 1, 0], [0, 0, 3, 0]]},
	&"combate_m1": {"size": Vector2i(4, 4), "h": 7.0, "role": &"combate_m", "sockets": [[1, 3, 2, 0], [2, 0, 0, 0], [3, 2, 1, 0], [0, 1, 3, 0]]},
	&"combate_m2": {"size": Vector2i(5, 4), "h": 7.0, "role": &"combate_m", "sockets": [[2, 3, 2, 0], [4, 1, 1, 0], [2, 0, 0, 0], [0, 2, 3, 0]]},
	&"combate_l1": {"size": Vector2i(5, 5), "h": 7.0, "role": &"combate_l", "sockets": [[2, 4, 2, 0], [2, 0, 0, 0], [0, 2, 3, 0], [4, 2, 1, 0]]},
	&"combate_l2": {"size": Vector2i(5, 6), "h": 7.0, "role": &"combate_l", "sockets": [[2, 5, 2, 0], [2, 0, 0, 1], [0, 3, 3, 0], [4, 3, 1, 0]]},
	&"bifurcacion": {"size": Vector2i(3, 3), "h": 7.0, "role": &"bifurcacion", "sockets": [[1, 2, 2, 0], [1, 0, 0, 0], [0, 1, 3, 0], [2, 1, 1, 0]]},
	&"cofre": {"size": Vector2i(2, 3), "h": 5.0, "role": &"cofre", "sockets": [[0, 2, 2, 0]]},
	&"santuario": {"size": Vector2i(3, 3), "h": 7.0, "role": &"santuario", "sockets": [[1, 2, 2, 0], [1, 0, 0, 0], [0, 1, 3, 0], [2, 1, 1, 0]]},
	&"elite": {"size": Vector2i(5, 5), "h": 7.0, "role": &"elite", "sockets": [[2, 4, 2, 0], [2, 0, 0, 0]]},
	&"acertijo": {"size": Vector2i(3, 4), "h": 5.0, "role": &"acertijo", "sockets": [[1, 3, 2, 0]]},
	&"trampa": {"size": Vector2i(2, 4), "h": 5.0, "role": &"trampa", "sockets": [[0, 3, 2, 0], [1, 0, 0, 0]]},
	&"vista": {"size": Vector2i(4, 3), "h": 10.0, "role": &"vista", "sockets": [[0, 2, 2, 0], [3, 0, 0, 0], [3, 2, 1, 0]]},
	&"osario": {"size": Vector2i(3, 4), "h": 5.0, "role": &"osario", "sockets": [[1, 3, 2, 0], [0, 1, 3, 0]]},
	&"biblioteca": {"size": Vector2i(4, 4), "h": 10.0, "role": &"biblioteca", "sockets": [[1, 3, 2, 0], [3, 1, 1, 0]]},
	&"arena_jefe": {"size": Vector2i(7, 7), "h": 10.0, "role": &"arena", "sockets": [[3, 6, 2, 0]], "rots": [0, 2]},
	&"pasillo_recto": {"size": Vector2i(1, 1), "h": 5.0, "role": &"pasillo", "sockets": [[0, 0, 2, 0], [0, 0, 0, 0]]},
	&"pasillo_codo": {"size": Vector2i(1, 1), "h": 5.0, "role": &"pasillo", "sockets": [[0, 0, 2, 0], [0, 0, 1, 0]]},
	&"pasillo_escalera": {"size": Vector2i(1, 1), "h": 7.0, "role": &"pasillo", "sockets": [[0, 0, 2, 0], [0, 0, 0, 1]]},
	&"pasillo_derrumbado": {"size": Vector2i(1, 2), "h": 5.0, "role": &"pasillo", "sockets": [[0, 1, 2, 0], [0, 0, 0, 0]]},
}

static func by_role(role: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in ROOMS:
		if ROOMS[id].role == role:
			out.append(id)
	return out

static func is_corridor(id: StringName) -> bool:
	return ROOMS[id].role == &"pasillo"

static func scene(id: StringName) -> PackedScene:
	return load(PATH % id)

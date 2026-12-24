class_name DungeonGenerator
## Datos puros y sembrados: grafo de salas → grilla de 4 m sin solapes → validado antes de instanciar.
## Layout: {template, seed, rooms: [{id, template, role, cell, rot, level, size, main}],
##          links: [{a, sa, b, sb, lock}], start, boss, key_room}
## lock: "" libre · "llave" · "sello" (se abre al limpiar la sala a) · "atajo" (reja de un solo lado)

const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const ATTEMPTS := 60

## Nodo del grafo: [rol, padre, lock, plantilla fija o ""]
const CRIPTA := [
	[&"entrada", -1, "", &"entrada"],
	[&"combate_s", 0, "", &"combate_s1"],
	[&"vista", 1, "", &"vista"],
	[&"bifurcacion", 2, "", &"bifurcacion"],
	[&"combate_m", 3, "", &"combate_m1"],
	[&"santuario", 4, "", &"santuario"],
	[&"combate_l", 5, "llave", &""],
	[&"elite", 6, "", &"elite"],
	[&"arena", 7, "sello", &"arena_jefe"],
	[&"cofre", 3, "", &"cofre"],
	[&"osario", 3, "", &"osario"],
	[&"trampa", 4, "", &"trampa"],
	[&"biblioteca", 11, "", &"biblioteca"],
	[&"acertijo", 5, "", &"acertijo"],
]
const CRIPTA_KEY := 12

## template: &"cripta" (grafo fijo) o &"abismo" (grafo generado con main_path y branches).
static func generate(template: StringName, seed_value: int, main_path: int = 6, branches: int = 3) -> Dictionary:
	for i in ATTEMPTS:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([seed_value, i])
		var graph: Array = CRIPTA if template == &"cripta" else _random_graph(rng, main_path, branches)
		var key: int = CRIPTA_KEY if template == &"cripta" else graph.size() - 1
		var layout := _place(rng, graph)
		if layout.is_empty():
			continue
		layout.merge({"template": template, "seed": seed_value, "attempt": i, "key_room": key})
		_add_shortcuts(rng, layout)
		if validate(layout).is_empty():
			return layout
	push_error("DungeonGenerator: sin layout para %s %d" % [template, seed_value])
	return {}

static func _random_graph(rng: RandomNumberGenerator, main_path: int, branches: int) -> Array:
	var graph: Array = [[&"entrada", -1, "", &"entrada"]]
	var combat: Array[StringName] = [&"combate_s", &"combate_m", &"bifurcacion", &"combate_m", &"combate_l"]
	var mid := main_path / 2
	for i in main_path:
		var role: StringName = combat[mini(i * combat.size() / main_path, combat.size() - 1)]
		if i == mid:
			role = &"santuario"
		elif i == main_path - 1:
			role = &"elite"
		graph.append([role, graph.size() - 1, "llave" if i == mid + 1 else "", &""])
	graph.append([&"arena", graph.size() - 1, "sello", &"arena_jefe"])
	var side: Array[StringName] = [&"cofre", &"osario", &"acertijo", &"trampa", &"biblioteca", &"vista"]
	for b in branches - 1:
		var hosts := range(1, main_path).filter(func(n: int) -> bool: return _free_slots(graph, n) > 0)
		if hosts.is_empty():
			break
		var role: StringName = side.pop_at(rng.randi() % side.size())
		graph.append([role, hosts[rng.randi() % hosts.size()], "", &""])
	# La llave va en una rama anterior a la puerta, al final de la lista.
	var early := range(1, mid + 1).filter(func(n: int) -> bool: return _free_slots(graph, n) > 0)
	graph.append([&"cofre", early[rng.randi() % early.size()] if not early.is_empty() else 1, "", &""])
	return graph

static func _free_slots(graph: Array, n: int) -> int:
	var max_sockets := 0
	for id in RoomCatalog.by_role(graph[n][0]):
		max_sockets = maxi(max_sockets, (RoomCatalog.ROOMS[id].sockets as Array).size())
	var used := 1
	for node: Array in graph:
		if node[1] == n:
			used += 1
	return max_sockets - used

## Celda y dirección de la boca ya rotada, relativas al origen de la sala.
static func rotated_socket(template: StringName, index: int, rot: int) -> Dictionary:
	var def: Dictionary = RoomCatalog.ROOMS[template]
	var s: Array = def.sockets[index]
	var c := Vector2i(s[0], s[1])
	var size: Vector2i = def.size
	for i in rot:
		c = Vector2i(size.y - 1 - c.y, c.x)
		size = Vector2i(size.y, size.x)
	return {"cell": c, "dir": (int(s[2]) + rot) % 4, "level": int(s[3])}

static func rotated_size(template: StringName, rot: int) -> Vector2i:
	var s: Vector2i = RoomCatalog.ROOMS[template].size
	return Vector2i(s.y, s.x) if rot % 2 else s

## Boca en coordenadas de mundo: {cell, dir, level, out: celda vecina}.
static func world_socket(room: Dictionary, index: int) -> Dictionary:
	var s := rotated_socket(room.template, index, room.rot)
	s.cell += room.cell as Vector2i
	s.level += int(room.level)
	s.out = (s.cell as Vector2i) + DIRS[s.dir]
	return s

static func _place(rng: RandomNumberGenerator, graph: Array) -> Dictionary:
	var rooms: Array = []
	var links: Array = []
	var cells: Dictionary = {}
	var by_node: Dictionary = {}
	for n in graph.size():
		var node: Array = graph[n]
		var options: Array[StringName] = []
		if node[3] != &"":
			options = [node[3]]
		else:
			options = RoomCatalog.by_role(node[0])
		var children := 0
		for other: Array in graph:
			if other[1] == n:
				children += 1
		var placed := false
		if n == 0:
			var room := _room(0, options[0], Vector2i.ZERO, rng.randi() % 4, 0, true)
			_occupy(cells, room)
			rooms.append(room)
			by_node[0] = 0
			continue
		var parent: Dictionary = rooms[by_node[node[1]]]
		var exits: Array = range((RoomCatalog.ROOMS[parent.template].sockets as Array).size()).filter(
			func(i: int) -> bool: return not _socket_used(links, parent.id, i))
		_shuffle(rng, exits)
		_shuffle(rng, options)
		var hall_sets := _corridor_sets(rng)
		for exit: int in exits:
			for halls: Array in hall_sets:
				var mark := rooms.size()
				var link_mark := links.size()
				var from_room := parent
				var from_socket := exit
				var ok := true
				for h: StringName in halls:
					var fit := _fit(rng, cells, rooms, from_room, from_socket, h, 0, graph)
					if fit.is_empty():
						ok = false
						break
					links.append({"a": from_room.id, "sa": from_socket, "b": fit.room.id, "sb": fit.entry, "lock": ""})
					from_room = fit.room
					from_socket = 1 - int(fit.entry)
				if ok:
					for t in options:
						var fit := _fit(rng, cells, rooms, from_room, from_socket, t, children, graph)
						if not fit.is_empty():
							fit.room.main = _is_main(graph, n)
							fit.room.node = n
							links.append({"a": from_room.id, "sa": from_socket, "b": fit.room.id, "sb": fit.entry, "lock": ""})
							by_node[n] = fit.room.id
							placed = true
							break
				if placed:
					# La cerradura va en la boca de salida de la sala padre.
					links[link_mark].lock = node[2]
					break
				while rooms.size() > mark:
					_release(cells, rooms.pop_back())
				links.resize(link_mark)
			if placed:
				break
		if not placed:
			return {}
	var arena := -1
	for r: Dictionary in rooms:
		if r.role == &"arena":
			arena = r.id
	return {"rooms": rooms, "links": links, "start": 0, "boss": arena,
		"ids": by_node}

static func _is_main(graph: Array, n: int) -> bool:
	for i in graph.size():
		if graph[i][0] == &"arena":
			var k: int = i
			while k >= 0:
				if k == n:
					return true
				k = graph[k][1]
	return false

static func _corridor_sets(rng: RandomNumberGenerator) -> Array:
	var short: Array = [[], [&"pasillo_recto"], [&"pasillo_codo"], [&"pasillo_escalera"], [&"pasillo_derrumbado"]]
	var long: Array = [[&"pasillo_recto", &"pasillo_codo"], [&"pasillo_codo", &"pasillo_codo"],
		[&"pasillo_escalera", &"pasillo_codo"], [&"pasillo_codo", &"pasillo_recto", &"pasillo_codo"]]
	_shuffle(rng, short)
	_shuffle(rng, long)
	# Un pasillo casi siempre; puerta contra puerta solo como recurso.
	short.erase([])
	return short + [[]] + long

static func _fit(rng: RandomNumberGenerator, cells: Dictionary, rooms: Array, from: Dictionary, socket: int,
		template: StringName, children: int, _graph: Array) -> Dictionary:
	var def: Dictionary = RoomCatalog.ROOMS[template]
	var count: int = (def.sockets as Array).size()
	if count < children + 1:
		return {}
	var out := world_socket(from, socket)
	var rots: Array = (def.get("rots", [0, 1, 2, 3]) as Array).duplicate()
	var entries: Array = range(count)
	_shuffle(rng, rots)
	_shuffle(rng, entries)
	for rot: int in rots:
		for e: int in entries:
			var s := rotated_socket(template, e, rot)
			if s.dir != (out.dir + 2) % 4:
				continue
			var room := _room(rooms.size(), template, (out.out as Vector2i) - (s.cell as Vector2i), rot, int(out.level) - int(s.level), false)
			if not _is_free(cells, room):
				continue
			# Las salidas libres que la sala necesita no pueden dar contra otra sala.
			var open := 0
			for i in count:
				if i != e and not cells.has(world_socket(room, i).out):
					open += 1
			if open < children:
				continue
			_occupy(cells, room)
			rooms.append(room)
			return {"room": room, "entry": e}
	return {}

static func _room(id: int, template: StringName, cell: Vector2i, rot: int, level: int, main: bool) -> Dictionary:
	return {"id": id, "template": template, "role": RoomCatalog.ROOMS[template].role, "cell": cell, "rot": rot,
		"level": level, "size": rotated_size(template, rot), "main": main, "node": 0 if main else -1}

static func _each_cell(room: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in (room.size as Vector2i).x:
		for z in (room.size as Vector2i).y:
			out.append((room.cell as Vector2i) + Vector2i(x, z))
	return out

static func _is_free(cells: Dictionary, room: Dictionary) -> bool:
	return _each_cell(room).all(func(c: Vector2i) -> bool: return not cells.has(c))

static func _occupy(cells: Dictionary, room: Dictionary) -> void:
	for c in _each_cell(room):
		cells[c] = room.id

static func _release(cells: Dictionary, room: Dictionary) -> void:
	for c in _each_cell(room):
		cells.erase(c)

static func _socket_used(links: Array, room: int, socket: int) -> bool:
	return links.any(func(l: Dictionary) -> bool: return (l.a == room and l.sa == socket) or (l.b == room and l.sb == socket))

static func _shuffle(rng: RandomNumberGenerator, a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t

## Atajos: bocas libres enfrentadas entre salas del mismo sector (sin saltarse cerraduras).
static func _add_shortcuts(rng: RandomNumberGenerator, layout: Dictionary) -> void:
	var zone := zones(layout)
	var free: Array = []
	for r: Dictionary in layout.rooms:
		if r.role in [&"arena", &"elite", &"pasillo"]:
			continue
		for i in (RoomCatalog.ROOMS[r.template].sockets as Array).size():
			if not _socket_used(layout.links, r.id, i):
				free.append([r, i])
	_shuffle(rng, free)
	var made := 0
	for a: Array in free:
		for b: Array in free:
			if made >= 2 or a[0].id >= b[0].id or _socket_used(layout.links, a[0].id, a[1]) or _socket_used(layout.links, b[0].id, b[1]):
				continue
			var sa := world_socket(a[0], a[1])
			var sb := world_socket(b[0], b[1])
			if sa.out == sb.cell and sb.out == sa.cell and sa.level == sb.level and zone[a[0].id] == zone[b[0].id]:
				layout.links.append({"a": a[0].id, "sa": a[1], "b": b[0].id, "sb": b[1], "lock": "atajo"})
				made += 1

## Sector de cada sala: cuántas cerraduras hay que cruzar desde la entrada.
static func zones(layout: Dictionary) -> Dictionary:
	var out := {layout.start: 0}
	var queue: Array = [layout.start]
	while not queue.is_empty():
		var id: int = queue.pop_front()
		for l: Dictionary in layout.links:
			if l.lock == "atajo":
				continue
			var next: int = l.b if l.a == id else (l.a if l.b == id else -1)
			if next >= 0 and not out.has(next):
				out[next] = int(out[id]) + (0 if l.lock == "" else 1)
				queue.append(next)
	return out

## Distancia en salas desde la entrada (sin contar pasillos).
static func depths(layout: Dictionary) -> Dictionary:
	var out := {layout.start: 0}
	var queue: Array = [layout.start]
	while not queue.is_empty():
		var id: int = queue.pop_front()
		for l: Dictionary in layout.links:
			if l.lock == "atajo":
				continue
			var next: int = l.b if l.a == id else (l.a if l.b == id else -1)
			if next >= 0 and not out.has(next):
				out[next] = int(out[id]) + (0 if layout.rooms[next].role == &"pasillo" else 1)
				queue.append(next)
	return out

## Salas alcanzables; la llave abre lo suyo solo después de pisar su sala; "sello" se abre desde su sala.
static func reachable(layout: Dictionary, with_key: bool = true) -> Dictionary:
	var seen := {layout.start: true}
	var key_id: int = layout.ids.get(layout.key_room, -1)
	var grew := true
	while grew:
		grew = false
		for l: Dictionary in layout.links:
			if l.lock == "atajo" or (l.lock == "llave" and not (with_key and seen.has(key_id))):
				continue
			for pair: Array in [[l.a, l.b], [l.b, l.a]]:
				if seen.has(pair[0]) and not seen.has(pair[1]):
					seen[pair[1]] = true
					grew = true
	return seen

static func validate(layout: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var cells: Dictionary = {}
	for r: Dictionary in layout.rooms:
		for c in _each_cell(r):
			if cells.has(c):
				errors.append("solape %s" % c)
			cells[c] = r.id
	var used: Dictionary = {}
	for l: Dictionary in layout.links:
		var a := world_socket(layout.rooms[l.a], l.sa)
		var b := world_socket(layout.rooms[l.b], l.sb)
		if a.out != b.cell or b.out != a.cell or a.level != b.level or (a.dir + 2) % 4 != b.dir:
			errors.append("bocas no enfrentadas %d-%d" % [l.a, l.b])
		for k: Vector2i in [Vector2i(l.a, l.sa), Vector2i(l.b, l.sb)]:
			if used.has(k):
				errors.append("boca usada dos veces %s" % k)
			used[k] = true
	if layout.boss < 0:
		return errors + PackedStringArray(["sin arena"])
	if reachable(layout).size() != layout.rooms.size():
		errors.append("salas inalcanzables")
	if layout.links.any(func(l: Dictionary) -> bool: return l.lock == "llave"):
		if reachable(layout, false).has(layout.boss):
			errors.append("la llave no hace falta")
		if not reachable(layout, false).has(layout.ids.get(layout.key_room, -1)):
			errors.append("llave detrás de su cerradura")
	var d := depths(layout)
	for id: int in d:
		if id != layout.boss and d[id] >= d[layout.boss]:
			errors.append("la arena no es la sala más lejana (%d)" % id)
	return errors

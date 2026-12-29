class_name Apoyo
## Los objetos sueltos de los lugares tienen que estar apoyados: si flotan más de 15 cm o quedaron
## enterrados, se bajan o suben al armar la región.

const TOL := 0.15
const PIECES: Array[String] = ["barril", "caja", "costal", "lena", "carro", "heno", "mesa", "silla", "olla",
	"herramientas", "rueda", "velas", "yunque", "Farol", "tumba_a", "tumba_b", "huesos", "calaveras", "fogata",
	"tienda", "jaula", "altar_antiguo", "estatua_llorona", "estatua_guardian", "columna_a", "columna_b",
	"columna_caida", "escombros", "puesto_mercado", "pozo", "baul", "estanteria", "Espantapajaros", "Nido",
	"Colmena", "Banco", "Equilibrio"]


static func is_piece(node: Node) -> bool:
	return node is Node3D and String(node.name).rstrip("0123456789_") in PIECES


## Caja visible del objeto, en coordenadas de `root`.
static func bounds(node: Node3D, root: Node3D) -> AABB:
	var out := AABB()
	var first := true
	var meshes: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	var to_root := root.global_transform.affine_inverse()
	for mi: MeshInstance3D in meshes:
		if mi.mesh == null:
			continue
		var box := (to_root * mi.global_transform) * mi.mesh.get_aabb()
		out = box if first else out.merge(box)
		first = false
	return out


## Cajas de lo que puede sostener algo (mostradores, estantes, y los pisos y puentes con colisión), por
## celda de 4 m. Sale de la geometría: no hace falta esperar a la física.
static func _furniture(root: Node3D) -> Dictionary:
	var out := {}
	var to_root := root.global_transform.affine_inverse()
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh != null and not _inside_piece(mi, root):
			_file(out, (to_root * mi.global_transform) * mi.mesh.get_aabb(), 16.0)
	for cs: CollisionShape3D in root.find_children("*", "CollisionShape3D", true, false):
		# El relieve ya se mide aparte; las zonas (Area3D) no sostienen nada.
		if cs.shape != null and not cs.shape is HeightMapShape3D and cs.get_parent() is StaticBody3D and not _inside_piece(cs, root):
			_file(out, (to_root * cs.global_transform) * cs.shape.get_debug_mesh().get_aabb(), 40.0)
	return out


static func _file(cells: Dictionary, box: AABB, limit: float) -> void:
	if maxf(box.size.x, box.size.z) > limit:
		return
	var lo := Vector2i((Vector2(box.position.x, box.position.z) / 4.0).floor())
	var hi := Vector2i((Vector2(box.end.x, box.end.z) / 4.0).floor())
	for z in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			(cells.get_or_add(Vector2i(x, z), []) as Array).append(box)


static func _inside_piece(node: Node, root: Node) -> bool:
	while node != root and node != null:
		if is_piece(node):
			return true
		node = node.get_parent()
	return false


## Altura sobre la que descansa `box` según los muebles de abajo (o que lo contienen); -INF si ninguno.
static func rest_on(box: AABB, others: Array) -> float:
	var c := box.get_center()
	var best := -INF
	var foot := box.position.y
	for o: AABB in others:
		if c.x < o.position.x or c.x > o.end.x or c.z < o.position.z or c.z > o.end.z or o.position.y > foot + 0.1:
			continue
		# Metido dentro de un estante cuenta como apoyado.
		best = maxf(best, o.end.y if o.end.y <= foot + 0.1 else foot)
	return best


## Cuánto hay que moverlo en Y: <0 bajar, >0 subir, 0 está bien.
static func correction(box: AABB, support: float, ground: float) -> float:
	var bottom := box.position.y
	if bottom - support > TOL:
		return support - bottom - 0.02
	# Enterrado: el suelo le tapa más de la mitad (un poco hundido es a propósito).
	if ground - bottom > maxf(box.size.y * 0.5, TOL):
		return ground - bottom - 0.02
	return 0.0


## Revisa los objetos de `root` (ya en el árbol). Con `fix`, los corrige.
## Devuelve {mal: [[nombre, corrección]], apoyos: PackedVector4Array (x, y, z, radio) en el mundo}.
static func review(root: Node3D, fix: bool) -> Dictionary:
	var pieces: Array[Node3D] = []
	for n: Node in root.find_children("*", "Node3D", true, false):
		if is_piece(n) and not is_piece(n.get_parent()):
			pieces.append(n as Node3D)
	var boxes: Array[AABB] = []
	var cells := {} ## Vector2i (4 m) -> índices, para lo apilado sin colisión (velas sobre una mesa)
	for i in pieces.size():
		boxes.append(bounds(pieces[i], root))
		var c := boxes[i].get_center()
		(cells.get_or_add(Vector2i((Vector2(c.x, c.z) / 4.0).floor()), []) as Array).append(i)
	var furniture := _furniture(root)
	var terrain := root.get_node_or_null(^"Terrain") as Terrain
	var bad: Array = []
	var feet := PackedVector4Array()
	# De abajo hacia arriba: lo que sostiene se acomoda antes que lo que lleva encima.
	var order := range(pieces.size())
	order.sort_custom(func(a: int, b: int) -> bool: return boxes[a].position.y < boxes[b].position.y)
	for i: int in order:
		var box := boxes[i]
		if box.size == Vector3.ZERO:
			continue
		var c := box.get_center()
		var ground := terrain.height_at(c.x, c.z) if terrain else -INF
		var support := ground
		var cell := Vector2i((Vector2(c.x, c.z) / 4.0).floor())
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				for j: int in cells.get(cell + Vector2i(dx, dz), []):
					var o := boxes[j]
					if j != i and o.end.y <= box.position.y + 0.1 and c.x >= o.position.x and c.x <= o.end.x and c.z >= o.position.z and c.z <= o.end.z:
						support = maxf(support, o.end.y)
		support = maxf(support, rest_on(box, furniture.get(cell, [])))
		if support == -INF:
			continue
		var dy := correction(box, support, ground)
		if dy != 0.0:
			bad.append([String(root.get_path_to(pieces[i])), dy])
			if fix:
				pieces[i].global_position += Vector3.UP * dy
				box.position.y += dy
				boxes[i] = box
		var at := root.to_global(Vector3(c.x, box.position.y, c.z))
		var radius := clampf(maxf(box.size.x, box.size.z) * 0.6, 0.2, 2.2)
		feet.append(Vector4(at.x, at.y, at.z, radius))
	return {"mal": bad, "apoyos": feet}

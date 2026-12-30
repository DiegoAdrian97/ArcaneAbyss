class_name Pool
extends RefCounted
## Reserva de nodos por clave, guardados fuera del árbol (ni procesan ni se dibujan) en su contenedor.
## Cuando el contenedor sale del árbol (cambio de nivel) se libera todo. Quien devuelve deja el nodo limpio.

const META := &"pool"

## Uno guardado, o null si no hay.
static func take(holder: Node, key: StringName) -> Node:
	var idle: Array = holder.get_meta(META, {}).get(key, [])
	while not idle.is_empty():
		var n: Variant = idle.pop_back()
		if is_instance_valid(n) and not (n as Node).is_queued_for_deletion():
			return n
	return null

## Saca el nodo de su padre y lo guarda; pasado el límite, o sin contenedor vivo, lo libera.
static func give(holder: Node, key: StringName, node: Node, limit: int) -> void:
	if node.is_queued_for_deletion():
		return
	if not is_instance_valid(holder) or not holder.is_inside_tree() or holder.is_queued_for_deletion():
		node.queue_free()
		return
	if not holder.has_meta(META):
		holder.set_meta(META, {})
		var gone := clear.bind(holder)
		if not holder.tree_exiting.is_connected(gone):
			holder.tree_exiting.connect(gone)
	var all: Dictionary = holder.get_meta(META)
	var idle: Array = all.get_or_add(key, [])
	if node in idle:
		return
	if idle.size() >= limit:
		node.queue_free()
		return
	if node.get_parent():
		node.get_parent().remove_child(node)
	idle.append(node)

static func clear(holder: Node) -> void:
	var all: Dictionary = holder.get_meta(META, {})
	for idle: Array in all.values():
		for n: Variant in idle:
			if is_instance_valid(n):
				(n as Node).free()
	all.clear()

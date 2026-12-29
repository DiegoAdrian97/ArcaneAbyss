class_name NavTiles
extends RefCounted
## Cada baldosa de navegación lleva su capa: la búsqueda descarta las demás antes de la cuenta cara.

static var _tiles: Array[Dictionary] = [] ## {rect (mundo XZ), bit, rid, owner}
static var _count := 0


## Puede correr en un hilo: no toca la lista compartida.
static func survey(region: Region) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for child: Node in region.get_children():
		var nav := child as NavigationRegion3D
		if nav == null or nav.navigation_mesh == null:
			continue
		var rect := Rect2()
		var first := true
		for v: Vector3 in nav.navigation_mesh.get_vertices():
			var w := v + nav.position + region.position
			var p := Vector2(w.x, w.z)
			rect = Rect2(p, Vector2.ZERO) if first else rect.expand(p)
			first = false
		if first:
			continue
		var bit := 1 << (1 + _count % 31)
		_count += 1
		nav.navigation_layers = 1 | bit
		out.append({"rect": rect, "bit": bit, "rid": nav.get_rid(), "owner": region})
	return out


static func publish(tiles: Array[Dictionary]) -> void:
	_tiles.append_array(tiles)


static func forget(region: Region) -> void:
	_tiles = _tiles.filter(func(t: Dictionary) -> bool: return t.owner != region)


static func layers(a: Vector3, b: Vector3, margin := 40.0) -> int:
	var span := Rect2(Vector2(a.x, a.z), Vector2.ZERO).expand(Vector2(b.x, b.z)).grow(margin)
	var out := 0
	for t: Dictionary in _tiles:
		if span.intersects(t.rect, true):
			out |= int(t.bit)
	return out if out != 0 else 1


static func closest(map: RID, p: Vector3) -> Vector3:
	var best := Vector3.INF
	for t: Dictionary in _tiles:
		if (t.rect as Rect2).grow(6.0).has_point(Vector2(p.x, p.z)):
			var q := NavigationServer3D.region_get_closest_point(t.rid, p)
			if q.distance_squared_to(p) < best.distance_squared_to(p):
				best = q
	return best if best != Vector3.INF else NavigationServer3D.map_get_closest_point(map, p)

class_name PoiDetalles
extends PoiAfueras
## What fills the country between the big places: bridges over the streams and dozens of small wayside scenes
## (a broken cart, a circle of stones, a scarecrow...). Each one hides a reason to stop: a chest, a page, herbs, a view.

const GOODS := ["aldea", "ruinas", "cripta", "ciudad"]

var level := Vector2i(2, 9) ## of the chests, near and far
var closed: Array[Vector3] = [] ## x, z, radius: inside the walls nobody camps
var stone := false ## bridges of stone instead of timber
var _at := Vector2.ZERO
var _yaw := 0.0
var _used: Dictionary = {} ## 8 m cell -> Array[Vector2]
var _roads: PackedVector3Array ## x, z, half
var _water: PackedVector3Array ## x, z, half


# ------------------------------------------------------------------ bridges

## Every place where a road meets a stream.
func puentes() -> Node3D:
	var p := Node3D.new()
	p.name = "Puentes" + kit.region.capitalize()
	for b: Array in info.get("bridges", []):
		_bridge(p, Vector2(b[0], b[1]), Vector2(b[2], b[3]), b[4])
	return p


func _bridge(p: Node3D, a: Vector2, b: Vector2, width: float) -> void:
	var length := a.distance_to(b)
	var yaw := RegionKit.face(a.x, a.y, b.x, b.y)
	var y0 := kit.y(a.x, a.y) + 0.04
	var y1 := kit.y(b.x, b.y) + 0.04
	var steps := maxi(roundi(length / 2.2), 4)
	var rise := 0.35 + length * 0.03
	var at := func(t: float) -> float: return lerpf(y0, y1, t) + sin(t * PI) * rise
	var plank := "piedra_sillar" if stone else "madera_tabla"
	var frame := "piedra_rustica" if stone else "madera_viga"
	for i in steps:
		var h0: float = at.call(float(i) / steps)
		var h1: float = at.call(float(i + 1) / steps)
		var seg := length / steps
		var mid := a.lerp(b, (i + 0.5) / steps)
		var deck := Node3D.new()
		deck.name = "Tablon"
		deck.position = Vector3(mid.x, (h0 + h1) * 0.5, mid.y)
		deck.rotation = Vector3(atan2(h1 - h0, seg), yaw, 0)
		var span := Vector2(seg, h1 - h0).length() + 0.06
		var thick := 0.4 if stone else 0.2
		deck.add_child(kit.box(Vector3(width, thick, span), plank, Vector3(0, -thick, 0)), true)
		deck.add_child(kit.solid(Vector3(width, thick, span), Vector3(0, -thick, 0)), true)
		for s: float in [-1.0, 1.0]:
			if stone:
				deck.add_child(kit.box(Vector3(0.35, 0.75, span), frame, Vector3(s * (width * 0.5 - 0.1), 0, 0)), true)
			else:
				deck.add_child(kit.box(Vector3(0.14, 1.05, 0.14), frame, Vector3(s * width * 0.5, 0, seg * 0.45)), true)
				deck.add_child(kit.box(Vector3(0.1, 0.1, span), frame, Vector3(s * width * 0.5, 0.92, 0)), true)
			deck.add_child(kit.solid(Vector3(0.16, 0.95, span), Vector3(s * width * 0.5, 0, 0)), true)
		p.add_child(deck, true)
	for t: float in [0.3, 0.7]:
		for s: float in [-1.0, 1.0]:
			var post := kit.cylinder(0.34 if stone else 0.22, 0.28 if stone else 0.2, 3.4, frame)
			var c := a.lerp(b, t) + (b - a).normalized().orthogonal() * s * width * 0.42
			post.position = Vector3(c.x, float(at.call(t)) - 3.5, c.y)
			post.name = "Pilote"
			p.add_child(post, true)
	clear(a.x, a.y, 2.2)
	clear(b.x, b.y, 2.2)


# ------------------------------------------------------------------ where there is room

## Everything already built, the roads and the water: nobody parks a cart on top of them.
func survey(pois: Array[Node3D]) -> void:
	for poi in pois:
		_mark(poi, Vector2(poi.position.x, poi.position.z), 0)
	for name: String in roads:
		for q: Array in roads[name]["points"]:
			_roads.append(Vector3(q[0], q[2], roads[name]["half"]))
	var courses: Array = [[info["river_half"], info["river"]]]
	courses.append_array(info.get("streams", []))
	for c: Array in courses:
		for q: Array in c[1]:
			_water.append(Vector3(q[0], q[1], c[0]))
	for q: Array in info["pools"]:
		_water.append(Vector3(q[0], q[1], q[2]))


func _mark(node: Node, at: Vector2, depth: int) -> void:
	for c in node.get_children():
		var n := c as Node3D
		if n == null or n is EnemySpawner or n is TriggerZone:
			continue
		var here := at + Vector2(n.position.x, n.position.z)
		_use_up(here)
		if depth < 1:
			_mark(n, here, depth + 1)


func _use_up(at: Vector2) -> void:
	(_used.get_or_add(Vector2i(at / 8.0), []) as Array).append(at)


func room(x: float, z: float, r: float, slope := 0.2) -> bool:
	var half := (kit.data.size - 1) * 0.5 - 34.0
	if absf(x) > half or absf(z) > half:
		return false
	if closed.any(func(q: Vector3) -> bool: return Vector2(q.x, q.y).distance_to(Vector2(x, z)) < q.z + r):
		return false
	var h := kit.y(x, z)
	for i in 8:
		var a := TAU * i / 8.0
		if absf(kit.y(x + cos(a) * r, z + sin(a) * r) - h) > r * slope + 0.25:
			return false
	var here := Vector2(x, z)
	for q in _water:
		if Vector2(q.x, q.y).distance_to(here) < q.z + r + 1.5:
			return false
	for q in _roads:
		if Vector2(q.x, q.y).distance_to(here) < q.z + r + 0.6:
			return false
	var cell := Vector2i(here / 8.0)
	var reach := ceili((r + 7.0) / 8.0) + 1
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			for q: Vector2 in _used.get(cell + Vector2i(dx, dz), []):
				if q.distance_to(here) < r + 7.0:
					return false
	return true


# ------------------------------------------------------------------ the scenes

## [function, radius of the clearing, how many times at most, tag]
func _repertoire() -> Array:
	return [
		[_carro_volcado, 4.5, 6], [_campamento_viejo, 4.5, 6], [_circulo, 5.5, 4], [_estatua, 3.0, 6], [_tumba, 2.6, 6],
		[_muro_caido, 5.5, 6], [_arco_solo, 4.5, 4], [_pozo_seco, 3.5, 3], [_espantapajaros, 5.5, 4], [_lenador, 4.5, 5],
		[_altar, 3.4, 5], [_osamenta, 4.6, 4], [_roca_en_equilibrio, 3.0, 5], [_cristales, 3.6, 5], [_mercader_ausente, 3.8, 3],
		[_picnic, 4.2, 3], [_jaula, 2.6, 3], [_corro_de_hongos, 3.4, 6], [_nido, 3.0, 3], [_colmenas, 3.6, 4],
		[_mirador, 3.0, 5], [_banderines, 5.0, 5], [_huerto, 5.0, 4], [_espada_clavada, 2.4, 4], [_arbol_de_ofrendas, 4.0, 4],
		[_columnata, 5.5, 3], [_tronco_puente, 4.0, 5],
	]


## `count` scenes: two thirds beside the roads, where they are seen from the saddle, the rest out in the open.
func detalles(count: int, gap: float) -> Node3D:
	var p := DetailGroup.new()
	p.name = "Detalles" + kit.region.capitalize()
	var kinds := _repertoire()
	var uses := {}
	var done: Array[Vector2] = []
	var tries := 0
	var half := int((kit.data.size - 1) * 0.5) - 40
	var last := -1
	while done.size() < count and tries < count * 160:
		tries += 1
		var x := 0.0
		var z := 0.0
		var pick := kit.rng.randi_range(0, kinds.size() - 1)
		if pick == last or int(uses.get(pick, 0)) >= int(kinds[pick][2]):
			continue
		var r: float = kinds[pick][1]
		if tries % 3 != 0:
			var i := kit.rng.randi_range(1, _roads.size() - 1)
			var q := _roads[i]
			var d := Vector2(q.x - _roads[i - 1].x, q.y - _roads[i - 1].y)
			if d.length() > 12.0 or d.length() < 0.1:
				continue
			var side := d.normalized().orthogonal() * (1.0 if kit.rng.randf() < 0.5 else -1.0) * (q.z + r + kit.rng.randf_range(1.0, 9.0))
			x = q.x + side.x
			z = q.y + side.y
		else:
			x = kit.rng.randf_range(-half, half)
			z = kit.rng.randf_range(-half, half)
		var here := Vector2(x, z)
		if done.any(func(q: Vector2) -> bool: return q.distance_to(here) < gap) or not room(x, z, r):
			continue
		_scene(p, kinds[pick][0], x, z, r, _toward_road(here))
		uses[pick] = int(uses.get(pick, 0)) + 1
		last = pick
		done.append(here)
	print("escenas al paso: ", done.size())
	return p


func _toward_road(at: Vector2) -> float:
	var best := _roads[0]
	for q in _roads:
		if Vector2(q.x, q.y).distance_squared_to(at) < Vector2(best.x, best.y).distance_squared_to(at):
			best = q
	return RegionKit.face(at.x, at.y, best.x, best.y)


func _scene(p: Node3D, make: Callable, x: float, z: float, r: float, yaw: float) -> void:
	_at = Vector2(x, z)
	_yaw = yaw
	clear(x, z, r)
	make.call(p)
	_use_up(_at)


## Local (right, forward) of the current scene -> world. The scene faces the road: +fwd is towards it.
func _w(right: float, fwd: float) -> Vector2:
	return _at + Vector2(cos(_yaw), -sin(_yaw)) * right - Vector2(sin(_yaw), cos(_yaw)) * fwd


func _p(p: Node3D, name: String, right: float, fwd: float, turn: float = 0.0, scale: float = 1.0, dy: float = 0.0) -> Node3D:
	var q := _w(right, fwd)
	return kit.piece(p, [name], q.x, q.y, _yaw + turn, Callable(), scale, dy)


func _s(species: String, right: float, fwd: float, scale: float = 1.0) -> void:
	var q := _w(right, fwd)
	kit.scatter(species, q.x, q.y, scale)


func _b(p: Node3D, node: Node3D, right: float, fwd: float, turn: float = 0.0, dy: float = 0.0, name: String = "Pieza") -> Node3D:
	var q := _w(right, fwd)
	return kit.add(p, node, q.x, q.y, _yaw + turn, dy, name)


func _level() -> int:
	return int(lerpf(level.x, level.y, clampf(_at.length() / ((kit.data.size - 1) * 0.5), 0.0, 1.0)))


func _loot(p: Node3D, right: float, fwd: float, turn: float = 0.0, tier := "comun", chance := 1.0) -> void:
	if kit.rng.randf() > chance:
		return
	var q := _w(right, fwd)
	kit.chest(p, "cofre_%d_%d" % [q.x, q.y], q.x, q.y, _yaw + turn, tier, _level())


func _gather(p: Node3D, kind: String, right: float, fwd: float) -> void:
	var q := _w(right, fwd)
	kit.resource(p, kind, q.x, q.y)


func _glow(p: Node3D, color: Color, energy: float, radius: float, right: float, fwd: float, dy: float) -> void:
	var q := _w(right, fwd)
	kit.light(p, color, energy, radius, q.x, q.y, dy)


func _carro_volcado(p: Node3D) -> void:
	var cart_node := _p(p, "carro", 0, 0, 0.9)
	cart_node.rotation.z = 1.25
	cart_node.position.y += 0.55
	_p(p, "rueda", 2.4, 1.0, 0.7)
	_p(p, "caja", 1.6, -1.6, 0.4)
	_p(p, "costal", -1.9, 1.4, 1.1)
	_p(p, "costal", -2.7, 0.4, 0.2)
	_p(p, "barril", -2.2, -1.8)
	_loot(p, 2.7, -1.0, 2.4, "comun", 0.7)
	_s("flor_a", 3.2, 1.8)


func _campamento_viejo(p: Node3D) -> void:
	_p(p, "tienda", -1.6, -1.8, 0.3)
	_p(p, "fogata", 1.0, 0.6)
	_p(p, "lena", 2.8, -0.6, 1.2, 0.8)
	_p(p, "olla", 1.7, 1.2)
	_s("tronco_caido", 0.6, 2.6, 0.5)
	_loot(p, -3.2, 0.4, 1.0, "comun", 0.6)
	_gather(p, "hierba", 3.6, 2.0)


func _circulo(p: Node3D) -> void:
	var n := 7
	for i in n:
		var a := TAU * i / n
		var q := _w(cos(a) * 4.0, sin(a) * 4.0)
		_menhir(p, q.x, q.y, 1.8 + (i * 3 % 4) * 0.45)
	_p(p, "piso_circular", 0, 0, 0.0, 0.42, -0.03)
	_gather(p, "esencia", 0, 0)
	_glow(p, Color(0.55, 0.45, 1.0), 1.4, 9.0, 0, 0, 1.6)
	for i in 6:
		_s("flor_b", cos(i * 1.1) * 2.6, sin(i * 1.1) * 2.6, 0.9)


func _estatua(p: Node3D) -> void:
	_p(p, "estatua_llorona" if kit.rng.randf() < 0.6 else "estatua_guardian", 0, -0.6, 0.0, 0.8)
	_p(p, "velas", 0.7, 0.8)
	_p(p, "velas", -0.8, 0.9, 1.4)
	for i in 7:
		_s("flor_a" if i % 2 else "lavanda", cos(i * 0.9) * 1.9, sin(i * 0.9) * 1.4 + 0.2, 0.9)
	_glow(p, Color(1.0, 0.72, 0.4), 1.0, 5.0, 0, 0.8, 0.7)


func _tumba(p: Node3D) -> void:
	_p(p, "tumba_a" if kit.rng.randf() < 0.5 else "tumba_b", 0, -0.4)
	_p(p, "velas", 0.9, 0.6)
	for i in 5:
		_s("flor_a", -1.2 + i * 0.6, 1.1 + (i % 2) * 0.3, 0.9)
	_s("arbol_muerto_a", 1.9, -1.7, 0.6)


func _muro_caido(p: Node3D) -> void:
	_wall(p, ["muro_a"], _w(-2.4, -2.0).x, _w(-2.4, -2.0).y, _yaw + 0.15)
	_wall(p, ["muro_b"], _w(2.6, -1.6).x, _w(2.6, -1.6).y, _yaw - 0.35, 2.2, 0.9)
	_p(p, "columna_caida", 1.8, 1.8, 0.8)
	_p(p, "escombros", -2.8, 1.2, 0.3)
	_s("enredadera", -2.0, -1.4, 1.0)
	_s("arbusto_a", 3.8, 0.6, 0.8)
	_loot(p, -0.4, -1.0, 0.2, "raro", 0.45)
	_gather(p, "mineral" if kit.rng.randf() < 0.5 else "hierba", 4.0, -3.4)


func _arco_solo(p: Node3D) -> void:
	_p(p, "arco", 0, 0, 0.0, 0.9, -0.2)
	_p(p, "piso_circular", 0, 1.8, 0.0, 0.32, -0.04)
	_p(p, "columna_b", 3.2, -1.4)
	_p(p, "escombros", -3.0, -0.6, 1.2, 0.8)
	for i in 5:
		_s("helecho", -2.6 + i * 1.3, -2.2, 0.8)
	_loot(p, 0.0, -2.4, PI, "oculto", 0.5)


func _pozo_seco(p: Node3D) -> void:
	_p(p, "pozo", 0, 0)
	_p(p, "barril", 1.9, -0.8)
	_p(p, "olla", -1.6, 0.9)
	_gather(p, "hierba", 2.4, 1.6)
	for i in 4:
		_s("flor_b", -2.2 + i * 0.5, -1.6, 0.9)


func _scarecrow() -> Node3D:
	var n := Node3D.new()
	n.add_child(kit.box(Vector3(0.12, 2.3, 0.12), "madera_viga"), true)
	n.add_child(kit.box(Vector3(1.7, 0.1, 0.1), "madera_viga", Vector3(0, 1.55, 0)), true)
	n.add_child(kit.box(Vector3(0.62, 0.85, 0.26), "tela", Vector3(0, 0.95, 0)), true)
	for s: float in [-1.0, 1.0]:
		n.add_child(kit.box(Vector3(0.6, 0.24, 0.2), "tela", Vector3(s * 0.5, 1.45, 0)), true)
		n.add_child(kit.box(Vector3(0.2, 0.22, 0.14), "paja", Vector3(s * 0.88, 1.44, 0)), true)
	n.add_child(kit.boulder(Vector3(0.42, 0.46, 0.42), "paja", 5, Vector3(0, 2.05, 0)), true)
	n.add_child(kit.cylinder(0.42, 0.42, 0.05, "cuero", Vector3(0, 2.2, 0), 12), true)
	n.add_child(kit.cylinder(0.22, 0.16, 0.26, "cuero", Vector3(0, 2.24, 0), 10), true)
	n.add_child(kit.solid(Vector3(0.4, 2.2, 0.3)), true)
	return n


func _espantapajaros(p: Node3D) -> void:
	_b(p, _scarecrow(), 0, 0, 0.2, -0.1, "Espantapajaros")
	var crop: String = ["trigo", "girasol", "trigo"][kit.rng.randi_range(0, 2)]
	for r in 6:
		for c in 7:
			if absf(r - 2.5) + absf(c - 3.0) > 1.6:
				_s(crop, -3.6 + c * 1.2 + kit.rng.randf() * 0.2, -3.4 + r * 1.2, kit.rng.randf_range(0.85, 1.1))
	_p(p, "heno", 4.6, 2.6, 0.4)


func _lenador(p: Node3D) -> void:
	for q: Array in [[-2.6, 1.0], [2.4, 2.2], [3.0, -1.6], [-1.4, -2.6]]:
		_s("tocon", q[0], q[1], kit.rng.randf_range(0.9, 1.3))
	for i in 3:
		var log := kit.cylinder(0.28, 0.25, 3.4, "corteza", Vector3.ZERO, 8)
		log.rotation.z = PI * 0.5
		log.position.x = 1.7
		var holder := Node3D.new()
		holder.add_child(log, true)
		if i == 0:
			holder.add_child(kit.solid(Vector3(3.4, 0.9, 1.1), Vector3(0, -0.2, 0.3)), true)
		_b(p, holder, 0.2, -0.3 - (i % 2) * 0.58 - (0.3 if i == 2 else 0.0), 0.12, 0.26 + (0.48 if i == 2 else 0.0), "Tronco")
	_p(p, "lena", -3.0, -1.0, 0.7, 0.9)
	_p(p, "herramientas", 1.6, 1.6, 0.4)


func _altar(p: Node3D) -> void:
	_p(p, "altar_antiguo", 0, -0.5)
	_p(p, "velas", -1.3, 0.2)
	_p(p, "velas", 1.3, 0.1, 1.0)
	_p(p, "columna_a", -2.3, -1.6, 0.0, 0.7)
	_gather(p, "esencia", 2.2, 1.0)
	_glow(p, Color(1.0, 0.65, 0.35), 1.2, 7.0, 0, 0.4, 1.4)
	_s("hierba_medicinal", -1.8, 1.4)


## A curved rib or horn: `n` tapering bones along an arc.
func rib(h: float, spread: float, thick: float, mat: String = "hueso") -> Node3D:
	var node := Node3D.new()
	var prev := Vector3.ZERO
	var n := 7
	for i in n:
		var t := float(i + 1) / n
		var q := Vector3((t * t * 1.3 - t * 0.38) * spread, sin(t * PI * 0.5) * h, 0)
		var bone := kit.cylinder(thick * (1.15 - t * 0.75), thick * (1.0 - t * 0.75), prev.distance_to(q) * 1.08, mat, Vector3.ZERO, 7)
		var dir := (q - prev).normalized()
		bone.position = prev
		bone.rotation.z = -atan2(dir.x, dir.y)
		node.add_child(bone, true)
		prev = q
	return node


## Ribs in two rows over a line of vertebrae, and a skull at the far end.
func skeleton(p: Node3D, pairs: int, size: float, solid: bool) -> void:
	for i in pairs:
		var k := sin((i + 1.0) / (pairs + 1.0) * PI) * 0.45 + 0.6
		for s: float in [-1.0, 1.0]:
			var r := rib(size * k, -size * 0.42 * k, size * 0.055)
			if solid:
				r.add_child(kit.solid(Vector3(size * 0.14, size * 0.8, size * 0.14), Vector3(-size * 0.12, 0, 0)), true)
			_b(p, r, s * size * 0.42 * k, (i - pairs * 0.5) * size * 0.34, 0.0 if s > 0.0 else PI, -size * 0.06, "Costilla")
		_b(p, kit.boulder(Vector3(size * 0.2, size * 0.16, size * 0.28), "hueso", i), 0, (i - pairs * 0.5) * size * 0.34, 0.0, 0.05, "Vertebra")
	var skull := Node3D.new()
	skull.add_child(kit.boulder(Vector3(size * 0.62, size * 0.5, size * 0.8), "hueso", 3, Vector3(0, size * 0.24, 0)), true)
	skull.add_child(kit.boulder(Vector3(size * 0.36, size * 0.26, size * 0.6), "hueso", 8, Vector3(0, size * 0.12, -size * 0.52)), true)
	for s: float in [-1.0, 1.0]:
		skull.add_child(kit.boulder(Vector3.ONE * size * 0.16, "obsidiana", 4, Vector3(s * size * 0.17, size * 0.3, -size * 0.32)), true)
		var horn := rib(size * 0.5, size * 0.4, size * 0.05)
		horn.position = Vector3(s * size * 0.2, size * 0.42, size * 0.1)
		horn.rotation.y = 0.0 if s > 0.0 else PI
		skull.add_child(horn, true)
	if solid:
		skull.add_child(kit.solid(Vector3(size * 0.6, size * 0.5, size * 1.1), Vector3(0, 0, -size * 0.15)), true)
	_b(p, skull, 0, (pairs * 0.5 + 0.9) * size * 0.34 + size * 0.3, 0.12, 0.0, "Calavera")


func _osamenta(p: Node3D) -> void:
	skeleton(p, 6, 1.9, false)
	_s("arbusto_b", 2.4, -2.0, 0.8)
	_loot(p, -2.2, -2.4, 0.6, "comun", 0.4)


func _roca_en_equilibrio(p: Node3D) -> void:
	var n := Node3D.new()
	var y := 0.0
	var i := 0
	for s: Array in [[2.6, 1.5], [1.5, 1.1], [2.2, 1.0], [1.0, 0.8], [0.6, 0.5]]:
		n.add_child(kit.boulder(Vector3(s[0], s[1], s[0] * 0.85), "roca", 20 + i, Vector3(sin(i * 2.1) * 0.14, y + float(s[1]) * 0.45, 0)), true)
		y += float(s[1]) * 0.86
		i += 1
	n.add_child(kit.solid(Vector3(1.9, y, 1.7)), true)
	_b(p, n, 0, 0, kit.rng.randf() * TAU, -0.1, "Equilibrio")
	_gather(p, "mineral", 2.4, -1.2)


func _cristales(p: Node3D) -> void:
	for i in 5:
		var a := i * 1.4
		_s(["cristal_a", "cristal_b", "cristal_c"][i % 3], cos(a) * 1.7, sin(a) * 1.7, kit.rng.randf_range(0.5, 1.0))
	_gather(p, "esencia", 0.2, 0.0)
	_glow(p, Color(0.7, 0.4, 1.0), 1.8, 9.0, 0, 0, 1.2)
	_s("roca_c", 2.6, 0.8, 0.6)


func _mercader_ausente(p: Node3D) -> void:
	_p(p, "puesto_mercado", 0, -0.6)
	_p(p, "caja", 2.0, 0.2, 0.3)
	_p(p, "caja", 2.1, 1.1, 0.9)
	_p(p, "barril", -2.1, -0.4)
	_p(p, "costal", -1.9, 1.0, 0.5)
	_loot(p, 0.4, -2.2, PI, "comun", 0.8)


func _picnic(p: Node3D) -> void:
	_s("cerezo", -1.8, -2.2, 1.0)
	_p(p, "mesa", 0.6, 0.2, 0.1, 0.9)
	_p(p, "silla", 0.4, 1.4, 0.1)
	_p(p, "silla", 0.9, -1.0, PI + 0.3)
	_p(p, "olla", 2.0, 0.6)
	for i in 6:
		_s("flor_b" if i % 2 else "flor_a", -3.0 + i * 1.1, 2.4 + sin(i) * 0.5)


func _jaula(p: Node3D) -> void:
	_p(p, "jaula", 0, 0, 0.3)
	_p(p, "huesos", 1.4, 0.6, 0.4)
	_p(p, "calaveras", -1.3, 0.8, 1.1)
	_s("arbol_muerto_b", -1.0, -1.7, 0.8)


func _corro_de_hongos(p: Node3D) -> void:
	for i in 13:
		var a := TAU * i / 13.0
		_s(["hongo_a", "hongo_b", "hongo_c"][i % 3], cos(a) * 2.6, sin(a) * 2.6, kit.rng.randf_range(0.8, 1.5))
	_s("hongo_gigante", 0, -0.2, 0.55)
	_gather(p, "hierba", 1.1, 0.8)
	_glow(p, Color(0.35, 0.9, 0.75), 1.2, 7.0, 0, 0, 1.0)


func _nido(p: Node3D) -> void:
	var n := Node3D.new()
	for i in 20:
		var a := TAU * i / 20.0
		var stick := kit.cylinder(0.07, 0.04, 1.7, "corteza_muerta", Vector3(cos(a) * 1.25, 0.15 + (i % 4) * 0.12, sin(a) * 1.25), 5)
		stick.rotation = Vector3(PI * 0.5 - 0.15, -a + (0.3 if i % 2 else -0.3), 0)
		n.add_child(stick, true)
	for i in 3:
		n.add_child(kit.boulder(Vector3(0.42, 0.56, 0.42), "revoque", 30 + i, Vector3(cos(i * 2.1) * 0.35, 0.3, sin(i * 2.1) * 0.35)), true)
	n.add_child(kit.solid(Vector3(2.4, 0.4, 2.4)), true)
	_b(p, n, 0, 0, 0.0, 0.0, "Nido")
	_p(p, "huesos", 1.9, 1.0, 0.8)
	_loot(p, -1.9, -1.4, 0.6, "oculto", 0.6)


func _colmenas(p: Node3D) -> void:
	for i in 3:
		var hive := Node3D.new()
		hive.add_child(kit.box(Vector3(0.7, 0.14, 0.7), "madera_tabla", Vector3(0, 0.42, 0)), true)
		for sx: float in [-0.28, 0.28]:
			for sz: float in [-0.28, 0.28]:
				hive.add_child(kit.box(Vector3(0.08, 0.45, 0.08), "madera_viga", Vector3(sx, 0, sz)), true)
		for k in 4:
			hive.add_child(kit.cylinder(0.32 - k * 0.055, 0.29 - k * 0.06, 0.18, "paja", Vector3(0, 0.56 + k * 0.17, 0), 12), true)
		hive.add_child(kit.boulder(Vector3(0.12, 0.1, 0.06), "obsidiana", 1, Vector3(0, 0.68, -0.31)), true)
		hive.add_child(kit.solid(Vector3(0.7, 1.2, 0.7)), true)
		_b(p, hive, -1.6 + i * 1.6, -0.8 + (i % 2) * 0.5, 0.1 * i, 0.0, "Colmena")
	for i in 16:
		_s(["lavanda", "flor_a", "flor_b"][i % 3], -3.0 + (i % 8) * 0.85, 1.0 + (i / 8) * 0.9, 1.0)
	_gather(p, "hierba", 2.8, -1.6)


func _mirador(p: Node3D) -> void:
	var bench := Node3D.new()
	bench.add_child(kit.box(Vector3(1.9, 0.1, 0.45), "madera_tabla", Vector3(0, 0.45, 0)), true)
	bench.add_child(kit.box(Vector3(1.9, 0.4, 0.08), "madera_tabla", Vector3(0, 0.62, 0.24)), true)
	for s: float in [-0.75, 0.75]:
		bench.add_child(kit.box(Vector3(0.14, 0.46, 0.4), "piedra_rustica", Vector3(s, 0, 0)), true)
	bench.add_child(kit.solid(Vector3(1.9, 0.95, 0.5)), true)
	_b(p, bench, 0, 0, 0.0, 0.0, "Banco")
	var q := _w(1.8, -0.3)
	lantern(p, q.x, q.y)
	_s("arbol_dorado", -2.0, -1.8, 0.8)
	_gather(p, "hierba", -1.8, 1.4)


func _banderines(p: Node3D) -> void:
	var colors := ["tela", "cuero", "revoque", "bronce", "teja"]
	var tops: Array[Vector2] = [Vector2(-3.8, 0.6), Vector2(0.4, -2.6), Vector2(3.9, 1.0)]
	for i in 3:
		var pole := kit.block(Vector3(0.16, 3.6, 0.16), "madera_viga")
		_b(p, pole, tops[i].x, tops[i].y, 0.0, -0.1, "Mastil")
	for i in 2:
		var a := _w(tops[i].x, tops[i].y)
		var b := _w(tops[i + 1].x, tops[i + 1].y)
		var ya := kit.y(a.x, a.y) + 3.4
		var yb := kit.y(b.x, b.y) + 3.4
		for k in 9:
			var t := (k + 0.5) / 9.0
			var c := a.lerp(b, t)
			var y := lerpf(ya, yb, t) - sin(t * PI) * 0.8
			var flag := Node3D.new()
			flag.add_child(kit.box(Vector3(0.3, 0.36, 0.02), colors[(k + i) % 5], Vector3(0, -0.36, 0)), true)
			flag.add_child(kit.box(Vector3(a.distance_to(b) / 9.0 + 0.06, 0.02, 0.02), "cuero"), true)
			var tilt := atan2((lerpf(ya, yb, t + 0.05) - sin((t + 0.05) * PI) * 0.8) - (lerpf(ya, yb, t - 0.05) - sin((t - 0.05) * PI) * 0.8), a.distance_to(b) * 0.1)
			flag.get_child(1).rotation.z = tilt
			kit.add(p, flag, c.x, c.y, atan2(-(b.y - a.y), b.x - a.x), y - kit.y(c.x, c.y), "Banderin")
	_p(p, "altar_antiguo", 0.3, 1.2, 0.0, 0.5)
	_s("flor_a", 1.6, 1.4)
	_s("flor_b", -1.2, 1.6)


func _huerto(p: Node3D) -> void:
	for r in 4:
		var bed := kit.box(Vector3(6.4, 0.16, 0.7), "cuero")
		_b(p, bed, 0, -2.4 + r * 1.5, 0.0, 0.0, "Surco")
		for c in 6:
			_s(["lavanda", "girasol", "hierba_medicinal", "trigo"][r], -2.7 + c * 1.08, -2.4 + r * 1.5, 0.75)
	fence(p, [_w(-4.0, 3.2), _w(-4.0, -3.4), _w(4.0, -3.4), _w(4.0, 3.2)])
	_p(p, "herramientas", 3.0, 3.0, 0.4)
	_p(p, "costal", -3.0, 3.2, 0.4)


func _espada_clavada(p: Node3D) -> void:
	var sword := Node3D.new()
	sword.add_child(kit.box(Vector3(0.09, 1.1, 0.025), "hierro", Vector3(0, 0.2, 0)), true)
	sword.add_child(kit.box(Vector3(0.42, 0.07, 0.08), "bronce", Vector3(0, 1.28, 0)), true)
	sword.add_child(kit.cylinder(0.035, 0.035, 0.3, "cuero", Vector3(0, 1.34, 0), 8), true)
	sword.add_child(kit.boulder(Vector3.ONE * 0.1, "bronce", 2, Vector3(0, 1.68, 0)), true)
	sword.rotation.z = 0.12
	_b(p, sword, 0, 0, 0.4, 0.25, "Espada")
	_b(p, kit.boulder(Vector3(1.5, 0.8, 1.3), "roca", 77), 0, 0, 0.0, 0.05, "Piedra")
	_p(p, "huesos", 1.3, 0.5, 0.9)
	_glow(p, Color(0.8, 0.85, 1.0), 0.8, 5.0, 0, 0.3, 1.6)
	_s("flor_a", -1.4, 0.8)


func _arbol_de_ofrendas(p: Node3D) -> void:
	_s(["cerezo", "arbol_dorado", "arbol_otono", "sauce"][kit.rng.randi_range(0, 3)], 0, -0.8, 1.35)
	for i in 5:
		var a := -0.9 + i * 0.45
		_p(p, "velas", sin(a) * 2.2, cos(a) * 2.0 - 0.8, a)
	_p(p, "olla", 0.9, 1.6)
	_glow(p, Color(1.0, 0.7, 0.4), 1.4, 8.0, 0, 1.0, 1.2)
	_gather(p, "esencia", -2.6, 1.0)


func _columnata(p: Node3D) -> void:
	for i in 3:
		for s: float in [-1.0, 1.0]:
			_p(p, ["columna_a", "columna_b"][(i + int(s > 0)) % 2], s * 2.4, -3.0 + i * 2.8, i * 0.4)
	_p(p, "columna_caida", 0.4, 0.8, 1.3)
	_p(p, "escalinata", 0, -3.9, 0.0, 0.5, -0.1)
	_loot(p, 0.0, -2.2, 0.1, "raro", 0.6)
	_s("enredadera", 2.2, -2.8, 1.0)
	_s("helecho", -1.0, 1.8, 0.8)


func _tronco_puente(p: Node3D) -> void:
	_s("tronco_caido", 0, 0, 1.3)
	_s("raiz_a", -1.8, -1.0, 1.1)
	for i in 7:
		_s(["hongo_a", "hongo_b", "helecho"][i % 3], -2.2 + i * 0.75, 0.9 + (i % 2) * 0.4, 0.9)
	_gather(p, "hierba", 1.4, -1.6)

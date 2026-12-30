class_name PoiBase
extends RefCounted
## Shared compositions (and art-kit stand-ins) for POI builders.

var kit: RegionKit
var spots: Node3D


func spot(name: String, x: float, z: float, tx: float = -20.0, tz: float = 150.0) -> void:
	kit.add(spots, Marker3D.new(), x, z, RegionKit.face(x, z, tx, tz), 0.05, name)
	spots.get_node(name).add_to_group(&"spots", true)


func npc(parent: Node3D, id: String, x: float, z: float) -> void:
	var n := (load("res://scenes/interact/npc.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
	n.set(&"npc_id", StringName(id))
	kit.add(parent, n, x, z, 0.0, 0.1, "Npc_" + id)


## Removes undergrowth, rocks and grass under a built footprint.
func clear(x: float, z: float, r: float) -> void:
	for species: String in kit.veg:
		var list: Array = kit.veg[species]
		var out: Array = []
		for i in range(0, list.size(), 5):
			if Vector2(float(list[i]) - x, float(list[i + 2]) - z).length() > r:
				out.append_array(list.slice(i, i + 5))
		kit.veg[species] = out
	for dz in range(-int(r), int(r) + 1):
		for dx in range(-int(r), int(r) + 1):
			if dx * dx + dz * dz <= r * r:
				kit.data.grass[kit.data.index_at(x + dx, z + dz)] = 0


## Gate, lift or fallen log (src/world/interact/shortcut.gd). Loaded by path so a broken script only drops them.
func shortcut(parent: Node3D, kind: String, uid: String, x: float, z: float, yaw: float = 0.0, props: Dictionary = {}) -> void:
	var script := load("res://src/world/interact/shortcut.gd") as GDScript
	if script == null or not script.can_instantiate():
		kit.missing["atajo:" + uid + " (shortcut.gd no compila)"] = true
		return
	var node: Interactable = script.new()
	node.set(&"kind", kind)
	for key: String in props:
		node.set(key, props[key])
	kit.interact(parent, node, uid, x, z, yaw)


# ------------------------------------------------------------------ buildings (stand-ins until the art kit lands)

func _house(w: float, d: float, h: float) -> Node3D:
	var n := Node3D.new()
	n.add_child(kit.box(Vector3(w + 0.3, 0.8, d + 0.3), "piedra_rustica", Vector3(0, -0.2, 0)), true)
	n.add_child(kit.box(Vector3(w, h, d), "revoque", Vector3(0, 0.4, 0)), true)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			n.add_child(kit.box(Vector3(0.3, h, 0.3), "madera_viga", Vector3(sx * w * 0.5, 0.4, sz * d * 0.5)), true)
	n.add_child(kit.box(Vector3(w + 0.2, 0.25, d + 0.2), "madera_viga", Vector3(0, h + 0.3, 0)), true)
	n.add_child(kit.gable(w + 1.0, d + 1.2, d * 0.42, "teja", Vector3(0, h + 0.5, 0)), true)
	n.add_child(kit.box(Vector3(1.2, 2.2, 0.15), "madera_tabla", Vector3(0, 0.4, -d * 0.5 - 0.05)), true)
	for sx: float in [-0.3, 0.3]:
		n.add_child(kit.box(Vector3(0.8, 0.9, 0.1), "vidrio_luz", Vector3(sx * w, 1.6, -d * 0.5 - 0.03)), true)
	n.add_child(kit.box(Vector3(0.8, 2.4, 0.8), "piedra_rustica", Vector3(w * 0.28, h + 0.8, d * 0.15)), true)
	n.add_child(kit.solid(Vector3(w, h + 1.5, d)), true)
	return n


## A building: art model or stand-in, grass cleared, window light in front.
func building(parent: Node3D, names: Array, x: float, z: float, tx: float, tz: float, size: Vector3, scale: float = 1.0,
		lit: bool = true) -> void:
	var yaw := RegionKit.face(x, z, tx, tz)
	kit.piece(parent, names, x, z, yaw, _house.bind(size.x, size.z, size.y), scale, -0.05)
	clear(x, z, maxf(size.x, size.z) * 0.62 * scale)
	if lit:
		var front := Vector2(tx - x, tz - z).normalized() * (size.z * 0.5 * scale + 1.0)
		kit.light(parent, Color(1.0, 0.62, 0.3), 1.6, 8.0, x + front.x, z + front.y, 2.0)


func barrel() -> Node3D:
	var n := Node3D.new()
	n.add_child(kit.cylinder(0.34, 0.34, 0.9, "madera_tabla"), true)
	n.add_child(kit.cylinder(0.36, 0.36, 0.08, "hierro", Vector3(0, 0.2, 0)), true)
	n.add_child(kit.cylinder(0.36, 0.36, 0.08, "hierro", Vector3(0, 0.66, 0)), true)
	n.add_child(kit.solid(Vector3(0.65, 0.9, 0.65)), true)
	return n


func crate() -> Node3D:
	return kit.block(Vector3(0.8, 0.8, 0.8), "madera_tabla")


func woodpile() -> Node3D:
	var n := Node3D.new()
	for row in 3:
		for i in 5 - row:
			var log_mesh := kit.cylinder(0.16, 0.16, 1.2, "corteza", Vector3((i - (4 - row) * 0.5) * 0.33, 0.16 + row * 0.28, -0.6))
			log_mesh.rotation.x = PI * 0.5
			n.add_child(log_mesh, true)
	n.add_child(kit.solid(Vector3(1.7, 0.9, 1.2)), true)
	return n


func cart() -> Node3D:
	var n := Node3D.new()
	n.add_child(kit.box(Vector3(1.3, 0.12, 2.2), "madera_tabla", Vector3(0, 0.62, 0)), true)
	for sx: float in [-1.0, 1.0]:
		n.add_child(kit.box(Vector3(0.08, 0.45, 2.2), "madera_tabla", Vector3(sx * 0.65, 0.7, 0)), true)
		var wheel := kit.cylinder(0.55, 0.55, 0.12, "madera_viga", Vector3(sx * 0.82 + 0.06, 0.55, 0.2))
		wheel.rotation.z = PI * 0.5
		n.add_child(wheel, true)
		n.add_child(kit.box(Vector3(0.08, 0.08, 1.5), "madera_viga", Vector3(sx * 0.5, 0.55, -1.7)), true)
	n.add_child(kit.solid(Vector3(1.6, 1.1, 2.3)), true)
	return n


func sacks() -> Node3D:
	var n := Node3D.new()
	for i in 3:
		n.add_child(kit.boulder(Vector3(0.6, 0.7, 0.55), "tela", i + 3, Vector3(i * 0.5 - 0.5, 0.3, (i % 2) * 0.3)), true)
	n.add_child(kit.solid(Vector3(1.4, 0.6, 0.8)), true)
	return n


func stall(cloth: String = "tela") -> Node3D:
	var n := Node3D.new()
	n.add_child(kit.box(Vector3(2.4, 0.12, 1.1), "madera_tabla", Vector3(0, 0.9, 0)), true)
	for sx: float in [-1.15, 1.15]:
		for sz: float in [-0.5, 0.5]:
			n.add_child(kit.box(Vector3(0.12, 2.3 + sz * 0.5, 0.12), "madera_viga", Vector3(sx, 0, sz)), true)
	var roof := kit.box(Vector3(2.8, 0.07, 1.7), cloth, Vector3(0, 2.3, 0))
	roof.rotation.x = -0.22
	n.add_child(roof, true)
	for i in 5:
		n.add_child(kit.boulder(Vector3.ONE * 0.28, ["cuero", "paja", "bronce"][i % 3], i, Vector3(i * 0.4 - 0.8, 1.15, 0)), true)
	n.add_child(kit.solid(Vector3(2.4, 1.0, 1.1)), true)
	return n


func prop(parent: Node3D, name: String, x: float, z: float, yaw: float = -1.0) -> void:
	var make: Callable = {"barril": barrel, "caja": crate, "lena": woodpile, "carro": cart, "costal": sacks,
		"puesto_mercado": stall}[name]
	kit.piece(parent, [name], x, z, kit.rng.randf() * TAU if yaw < 0.0 else yaw, make)
	clear(x, z, 1.2)


## Fence along a polyline, one 2 m stretch at a time, following the ground.
func fence(parent: Node3D, points: Array) -> void:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var count := maxi(roundi(a.distance_to(b) / 2.0), 1)
		for k in count:
			var p := a.lerp(b, float(k) / count)
			var q := a.lerp(b, float(k + 1) / count)
			var mid := (p + q) * 0.5
			var length := p.distance_to(q)
			var yaw := atan2(-(q.y - p.y), q.x - p.x)
			var make := func() -> Node3D:
				var n := Node3D.new()
				for sx: float in [-0.5, 0.5]:
					n.add_child(kit.box(Vector3(0.16, 1.15, 0.16), "madera_viga", Vector3(sx * length, -0.15, 0)), true)
				var tilt := atan2(kit.y(q.x, q.y) - kit.y(p.x, p.y), length)
				for h: float in [0.45, 0.8]:
					var rail := kit.box(Vector3(length, 0.1, 0.07), "madera_tabla", Vector3(0, h, 0))
					rail.rotation.z = tilt
					n.add_child(rail, true)
				n.add_child(kit.solid(Vector3(length, 1.0, 0.15)), true)
				return n
			kit.piece(parent, ["cerca"], mid.x, mid.y, yaw, make)


func lantern(parent: Node3D, x: float, z: float) -> void:
	var l := Lantern.new()
	kit.add(parent, l, x, z, 0.0, 0.0, "Farol")


func sign_post(parent: Node3D, x: float, z: float, entries: Array) -> void:
	var n := Node3D.new()
	n.add_child(kit.box(Vector3(0.18, 2.4, 0.18), "madera_viga"), true)
	var i := 0
	for e: Array in entries: # [text, tx, tz]
		var yaw := RegionKit.face(x, z, e[1], e[2]) + PI * 0.5
		var board := Node3D.new()
		board.position.y = 2.15 - i * 0.36
		board.rotation.y = yaw
		board.add_child(kit.box(Vector3(1.3, 0.3, 0.07), "madera_tabla", Vector3(0.62, -0.15, 0)), true)
		for side: float in [-1.0, 1.0]:
			var label := Label3D.new()
			label.text = e[0]
			label.font_size = 44
			label.pixel_size = 0.004
			label.modulate = Color(0.92, 0.84, 0.66)
			label.position = Vector3(0.68, 0.0, side * 0.045)
			label.rotation.y = 0.0 if side > 0 else PI
			label.visibility_range_end = 30.0
			board.add_child(label, true)
		n.add_child(board, true)
		i += 1
	kit.add(parent, n, x, z, 0.0, 0.0, "Cartel")


func flame(parent: Node3D, x: float, z: float, dy: float, scale: float = 1.0) -> void:
	var f := FlameFx.new()
	f.size = scale
	kit.add(parent, f, x, z, 0.0, dy, "Llama")


func brazier(parent: Node3D, x: float, z: float, dy: float = 0.0, color := Color(1.0, 0.55, 0.2), energy: float = 3.0) -> void:
	var make := func() -> Node3D:
		var n := Node3D.new()
		n.add_child(kit.cylinder(0.3, 0.14, 1.0, "piedra_tallada"), true)
		n.add_child(kit.cylinder(0.2, 0.55, 0.35, "bronce", Vector3(0, 1.0, 0)), true)
		n.add_child(kit.solid(Vector3(0.8, 1.35, 0.8)), true)
		return n
	kit.piece(parent, ["brasero"], x, z, 0.0, make, 1.0, dy)
	flame(parent, x, z, dy + 1.1) # justo sobre las brasas
	kit.fire_light(parent, color, energy, 12.0, x, z, dy + 1.7)


func campfire(parent: Node3D, x: float, z: float) -> void:
	var make := func() -> Node3D:
		var n := Node3D.new()
		for i in 8:
			var a := TAU * i / 8
			n.add_child(kit.boulder(Vector3(0.35, 0.25, 0.3), "roca", i, Vector3(cos(a) * 0.6, 0.08, sin(a) * 0.6)), true)
		for i in 3:
			var stick := kit.cylinder(0.08, 0.06, 0.9, "corteza_muerta", Vector3(0, 0.08, 0))
			stick.rotation = Vector3(1.15, TAU * i / 3.0, 0)
			n.add_child(stick, true)
		return n
	kit.piece(parent, ["fogata"], x, z, 0.0, make)
	flame(parent, x, z, 0.1, 1.2)
	kit.fire_light(parent, Color(1.0, 0.55, 0.22), 3.0, 14.0, x, z, 1.2, true)
	kit.smoke(parent, x, z, 1.2, 16, 1.0)
	clear(x, z, 2.5)

extends SceneTree
## Vuelca las piezas grandes de cada lugar de Mundo.FIJOS, tal como las arma el juego, a un JSON que lee huellas.py.
## Uso: godot --headless --path . -s res://tools/mundo/huellas.gd -- salida.json

func _initialize() -> void:
	_volcar.call_deferred()

func _volcar() -> void:
	var out := {}
	var d := Mundo.datos()
	var suelos := {}
	for p: Dictionary in Mundo.FIJOS:
		var k := Mundo.clave(p.x, p.z)
		var c := Mundo.centro(k)
		if not suelos.has(k):
			suelos[k] = Sector._suelo(d, k, c, d.zona_en(c.x, c.z))
		var kit := RegionKit.new()
		kit.data = suelos[k]
		kit.horneado = false
		kit.rng.seed = hash(k)
		var root := Sector.Lugares.armar(kit, p, c)
		var rows: Array = []
		_piezas(root, Transform3D.IDENTITY, c, kit, rows)
		out["%s_%d_%d" % [p.t, p.x, p.z]] = rows
		root.free()
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("huellas: %d lugares" % out.size())
	quit()

## [clase, nombre, x, z, ancho, alto, fondo, rumbo, base sobre el suelo]: "s" = choca, "m" = se ve.
func _piezas(n: Node, up: Transform3D, c: Vector3, kit: RegionKit, rows: Array) -> void:
	var at := up * (n as Node3D).transform if n is Node3D else up
	var box := AABB()
	var kind := ""
	if n is CollisionShape3D and n.get_parent() is StaticBody3D and (n as CollisionShape3D).shape:
		box = (n as CollisionShape3D).shape.get_debug_mesh().get_aabb()
		kind = "s"
	elif n is MeshInstance3D and (n as MeshInstance3D).mesh:
		box = (n as MeshInstance3D).mesh.get_aabb()
		kind = "m"
	if kind != "":
		var side := at.basis.get_scale()
		var size := box.size * side.abs()
		var mid := at * box.get_center()
		if maxf(size.x, size.z) >= 1.5:
			var turned := at.basis.orthonormalized()
			var yaw := turned.get_euler().y
			var tall := AABB(turned * (-size * 0.5), Vector3.ZERO)
			for i in 8:
				tall = tall.expand(turned * ((Vector3(i & 1, (i >> 1) & 1, i >> 2) - Vector3.ONE * 0.5) * size))
			var who := n
			while who and who.scene_file_path == "" and who.get_parent():
				who = who.get_parent()
			rows.append([kind, who.scene_file_path.get_file() if who else "", snappedf(mid.x + c.x, 0.1), snappedf(mid.z + c.z, 0.1),
				snappedf(size.x, 0.1), snappedf(size.y, 0.1), snappedf(size.z, 0.1), snappedf(yaw, 0.01),
				snappedf(mid.y - tall.size.y * 0.5 - kit.y(clampf(mid.x, -127, 127), clampf(mid.z, -127, 127)), 0.1), snappedf(tall.size.y, 0.1)])
	for child in n.get_children():
		_piezas(child, at, c, kit, rows)

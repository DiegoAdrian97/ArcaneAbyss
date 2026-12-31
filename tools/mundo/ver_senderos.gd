extends Node
## Arma sectores con y sin senderos y compara: fuera de la franja no tiene que cambiar nada.

func _ready() -> void:
	var d := Mundo.datos()
	var todos := MundoData.senderos
	var vacio: Dictionary[Vector2i, Array] = {}
	print("sectores con sendero: %d" % todos.size())
	var ks := todos.keys()
	ks.sort()
	var malos := 0
	var hechos := 0
	var tiempo := 0
	for n in range(0, ks.size(), 9):
		var k: Vector2i = ks[n]
		if Sector.vacio(k):
			continue
		var c := Mundo.centro(k)
		MundoData.senderos = vacio
		var antes := Sector.armar(d, k)
		MundoData.senderos = todos
		var t0 := Time.get_ticks_msec()
		var luego := Sector.armar(d, k)
		tiempo += Time.get_ticks_msec() - t0
		var a: TerrainData = (antes.get_node(^"Terrain") as Terrain).data
		var b: TerrainData = (luego.get_node(^"Terrain") as Terrain).data
		var senda: PackedByteArray = Sector._senda(k, Vector2(c.x - 128, c.z - 128), 257, 1.0)[0]
		var r := {"alto": int(a.heights != b.heights), "pasto": 0, "suena": 0, "tinte": 0, "suelo": 0, "capas": 0, "franja": 0}
		var ancha := Sector._senda(k, Vector2(c.x - 128, c.z - 128), 257, 1.0)
		for i in senda.size():
			if senda[i] > 0:
				r.franja += 1
			elif a.grass[i] != b.grass[i]:
				r.pasto += 1
			elif a.surface[i] != b.surface[i] and not _cerca(k, c, i, 8.0):
				r.suena += 1
			elif (a.tint[i * 3] != b.tint[i * 3]) and not _cerca(k, c, i, 11.0):
				r.tinte += 1
		var pesos := [_pesos(a), _pesos(b)]
		var marca: PackedByteArray = Sector._senda(k, Vector2(c.x - 131.5, c.z - 131.5), 66, 4.0)[0]
		for i in 66 * 66:
			if marca[i] == 0:
				var dif := 0.0
				for m in 16:
					dif += absf(pesos[0][i * 16 + m] - pesos[1][i * 16 + m])
				if dif > 0.02:
					r.suelo += 1
		r.capas = "%s > %s" % [a.layers, b.layers]
		# La flora: lo que falta estaba en la franja, lo demás quedó igual.
		var va: VegData = (antes.get_node(^"Vegetation") as Vegetation).data
		var vb: VegData = (luego.get_node(^"Vegetation") as Vegetation).data
		var faltan := 0
		var corridas := 0
		for e: Variant in va.instances:
			var x: PackedFloat32Array = va.instances[e]
			var quedan := PackedFloat32Array()
			for i in range(0, x.size(), 5):
				if senda[b.index_at(x[i], x[i + 2])] == 0:
					quedan.append_array(x.slice(i, i + 5))
				else:
					faltan += 1
			var y: PackedFloat32Array = vb.instances.get(e, PackedFloat32Array())
			if quedan != y:
				corridas += absi(quedan.size() - y.size()) / 5 + 1
		r["plantas_sacadas"] = faltan
		r["plantas_distintas"] = corridas
		var mal: bool = r.alto or r.pasto or r.suena or r.tinte or r.suelo
		malos += int(mal)
		hechos += 1
		print(k, " ", d.zona_en(c.x, c.z), " ", "MAL " if mal else "ok ", r)
		antes.free()
		luego.free()
	print("RESUMEN: %d sectores, %d con cambios fuera de la franja, %d ms por sector" % [hechos, malos, tiempo / maxi(hechos, 1)])
	var ui := load("res://src/ui/region_map.gd")
	var radar := load("res://src/ui/hud_radar.gd")
	print("ui compila: ", ui != null and radar != null, " ", (load("res://assets/regions/continente/trazos.png") as Texture2D).get_size())
	get_tree().quit()

func _cerca(k: Vector2i, c: Vector3, i: int, lejos: float) -> bool:
	var at := Vector2(c.x - 128 + i % 257, c.z - 128 + i / 257)
	for t: Array in MundoData.senderos.get(k, []):
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, t[1], t[2])) < lejos:
			return true
	return false

func _pesos(t: TerrainData) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(66 * 66 * 16)
	for m in 2:
		var raw := ((t.control_a if m == 0 else t.control_b) as ImageTexture).get_image().get_data()
		for i in 66 * 66:
			for ch in 4:
				out[i * 16 + t.layers[m * 4 + ch]] += raw[i * 4 + ch] / 255.0
	return out

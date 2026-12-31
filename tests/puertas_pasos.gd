extends "res://tests/partida_bot_pasos.gd"
## Desde el centro de cada sala de la cripta se llega caminando a todas sus puertas y se cruza a la vecina.
##   T=560 tools/gd run --fixed-fps 60 -s res://tests/puertas.gd -- [semilla…]

func _run() -> void:
	GameSession.new_game(0, "Puertas", &"normal")
	await SceneRouter.start_game(0)
	await loaded()
	var seeds: Array = Array(OS.get_cmdline_user_args()).map(func(s: String) -> int: return s.to_int())
	if seeds.is_empty():
		seeds = [788746313] + range(1, 16)
	var cut := {}
	for s: int in seeds:
		await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": s, &"stratum": 0, &"depth": 1, &"modifiers": []})
		await frames(40)
		for l: Dictionary in dungeon.layout.links:
			for end: Array in [[l.a, l.sa], [l.b, l.sb]]:
				var room := dungeon.rooms[end[0]]
				var from := room_center(end[0]) if not room.markers(&"centro").is_empty() else Vector3.INF
				if from == Vector3.INF:
					continue
				var mouth := dungeon.socket_transform(end[0], end[1])
				var to := mouth.origin + mouth.basis.z * 1.3
				for off: float in [-0.6, 0.0, 0.5, 1.0]: # parado en el umbral también hay camino: ahí quedan los que persiguen
					for side: float in [-0.5, 0.0, 0.5]:
						var foot := mouth.origin + mouth.basis.z * off + mouth.basis.x * side
						var in_ := route(foot, from)
						var other: int = l.b if end[0] == l.a else l.a
						var where := "%s boca %d umbral con %s" % [dungeon.layout.rooms[end[0]].template, end[1], dungeon.layout.rooms[other].template]
						if (in_.is_empty() or in_[-1].distance_to(from) > 1.5) and not cut.has(where):
							_mesh_near(foot, where)
							cut[where] = "semilla %d sala %d: parado a %.1f / %.1f de la boca %s corta en %s" % [s, end[0], off, side, mouth.origin.snappedf(0.1), in_[-1].snappedf(0.1) if in_.size() else Vector3.ZERO]
				var path := route(from, to)
				var last: Vector3 = path[-1] if path.size() else from
				if last.distance_to(to) > 1.5:
					var key := "%s boca %d" % [dungeon.layout.rooms[end[0]].template, end[1]]
					if not cut.has(key):
						cut[key] = "semilla %d sala %d giro %.0f°: de %s a %s corta en %s" % [s, end[0], rad_to_deg(room.rotation.y), from.snappedf(0.1), to.snappedf(0.1), last.snappedf(0.1)]
	for k: String in cut:
		check(false, k, cut[k])
	print("PUERTAS: %d criptas, %d bocas sin camino" % [seeds.size(), cut.size()])
	get_tree().quit(1 if cut else 0)

## La malla alrededor del corte, para ver en el registro dónde se separan los polígonos.
func _mesh_near(at: Vector3, where: String) -> void:
	var nm := dungeon.navigation.navigation_mesh
	var points := nm.vertices
	var low := Vector3.INF
	for v: Vector3 in points:
		low = low.min(v)
	print("MALLA %s: parado en %s, mínimo %s" % [where, at, low])
	for i in nm.get_polygon_count():
		var ring := Array(nm.get_polygon(i)).map(func(k: int) -> Vector3: return points[k])
		if ring.any(func(v: Vector3) -> bool: return v.distance_to(at) < 3.0):
			print("  polígono %d: %s" % [i, ring.map(func(v: Vector3) -> Vector3: return v.snappedf(0.001))])

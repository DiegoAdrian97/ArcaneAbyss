extends "res://tests/test_case.gd"
## Caras, peinados y barbas: están todas, cada vecino es distinto y lo que elige el jugador se guarda.

func test_library_is_complete() -> void:
	eq([Rostro.CARAS.size(), Rostro.DEL_JUGADOR.size(), Rostro.PELOS.size(), Rostro.BARBAS.size() - 1], [24, 8, 12, 4], "caras, del jugador, peinados, barbas")
	for id: StringName in Rostro.CARAS:
		for file: String in ["%s.glb", "%s_piel.png", "%s_normal.png", "%s_rugo.png", "%s_ojos.png"]:
			ok(ResourceLoader.exists(Rostro.DIR + file % id), "falta " + file % id)
	for id: StringName in Rostro.PELOS.keys() + Rostro.BARBAS.keys():
		if id == &"":
			continue
		var n := (load(Rostro.DIR + id + ".glb") as PackedScene).instantiate()
		var mi := n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var fits := Rostro.CARAS.keys().filter(func(c: StringName) -> bool: return mi.find_blend_shape_by_name("cara_" + c) >= 0)
		eq(fits.size(), 23, "%s calza en las demás caras" % id)
		n.free()

func test_every_neighbour_is_someone() -> void:
	var seen := {}
	for d: NpcDefinition in Database.all(&"npc"):
		var a := Rostro.complete(d.aspecto)
		ok(not d.aspecto.is_empty(), "%s sin cara" % d.id)
		ok(a[&"cara"] not in Rostro.DEL_JUGADOR, "%s tiene una cara del jugador" % d.id)
		for k: StringName in [&"cara", &"pelo", &"barba", &"color"]:
			eq(a[k], StringName(str(d.aspecto.get(k, ""))), "%s: %s" % [d.id, k])
		var key := "%s/%s/%s/%s" % [a[&"cara"], a[&"pelo"], a[&"barba"], a[&"color"]]
		ok(not seen.has(key), "%s es igual a %s" % [d.id, seen.get(key, "")])
		seen[key] = d.id

func test_bodies_take_a_face() -> void:
	var done := {}
	for d: NpcDefinition in Database.all(&"npc"):
		if done.has(d.scene_path):
			continue
		done[d.scene_path] = true
		var n := (load(d.scene_path) as PackedScene).instantiate() as Node3D
		tree.root.add_child(n)
		var r := Rostro.dress_npc(n, StringName(d.scene_path.get_file().get_basename()), d.aspecto)
		ok(r != null and r.piece(&"cara") != null and r.piece(&"pelo") != null, d.scene_path)
		n.free()

func test_look_is_saved() -> void:
	var c := CharacterState.new()
	c.look = {&"cara": &"zaira", &"pelo": &"pelo_corona", &"barba": &"", &"color": &"caoba"}
	var back := CharacterState.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	eq(back.look, c.look, "ida y vuelta")
	eq(Rostro.complete({"cara": "nadie", "pelo": "x"})[&"cara"], &"teo", "lo desconocido cae en lo de fábrica")
	eq(CharacterState.from_dict({}).look[&"cara"], &"teo", "una partida vieja tiene cara")

func test_city_is_off_limits() -> void:
	var city := Continent.origin_of(&"ciudad")
	ok(Town.measure(city) > 0.0, "la plaza es ciudad")
	ok(Town.measure(city + Vector3(170, 0, 0)) < 0.0, "las afueras no")
	ok(Town.outward(city + Vector3(60, 0, 0)).x > 0.0, "se sale para afuera")

extends "res://tests/partida_bot_pasos.gd"
## Todo lo que se usa en una región (faros, cofres, altares, tiendas, notas) se alcanza a pie: hay dónde pararse al lado,
## desde ahí se lo ve, y se llega caminando desde la entrada.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/alcance.gd -- [valle|ciudad]

## Se llega trepando, saltando o en elevador: la navmesh no lo sabe.
const TREPAR := ["runa_hielo_atalaya", "runa_electricidad_torre", "secreto_elevador", "secreto_risco", "secreto_catarata",
	"espada_mesa"] # adentro de lo de Ysra: la navmesh no entra, se cruza la puerta (lo prueba la partida del bot)

func _run() -> void:
	var id := StringName(OS.get_cmdline_user_args()[0]) if not OS.get_cmdline_user_args().is_empty() else &"valle"
	World.stream = false
	GameSession.new_game(0, "Alcance", &"normal")
	GameSession.character.level = 30
	GameSession.world.region = id
	await SceneRouter.start_game(0)
	await loaded()
	await frames(20)
	var region := World.current.continent.regions[id]
	var map := region.get_world_3d().navigation_map
	var from := NavigationServer3D.map_get_closest_point(map, region.entry(&"inicio" if id == &"valle" else &"ciudad").origin)
	var total := 0
	var bad := 0
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		var it := n as Interactable
		var keeper := it is Npc.TalkArea and String((it.get_parent() as Npc).name).begins_with("Npc_") and _keeps_shop(it.get_parent() as Npc)
		if it == null or (it is Npc.TalkArea and not keeper) or it.get_parent() is MountActor or Region.of(it) != region or String(it.name) in TREPAR:
			continue
		total += 1
		var why := _reach(it, map, from)
		if why != "":
			bad += 1
			var at := it.global_position - region.position
			print("FALLA %s (%s) en %.1f, %.1f, %.1f: %s" % [it.uid, it.name, at.x, at.y, at.z, why])
	print("alcance %s: %d lugares, %d fallas" % [id, total, bad])
	get_tree().quit(1 if bad else 0)

## Los que atienden un local se prueban también: hay que poder entrar y hablarles por encima del mostrador.
func _keeps_shop(n: Npc) -> bool:
	return n.def.routine.any(func(e: Dictionary) -> bool: return String(e.get("point", "")).begins_with("tienda_"))

func _reach(it: Interactable, map: RID, from: Vector3) -> String:
	var space := it.get_world_3d().direct_space_state
	var middle := it.global_position + Vector3.UP * it.use_size.y * 0.5
	var body := CapsuleShape3D.new()
	body.radius = 0.35
	body.height = 1.7
	var stood := false
	var seen := false
	var best := INF
	for r: float in [0.9, 1.3, 1.8, 2.3, 2.8]:
		for k in 16:
			var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 16.0)
			var top := it.global_position + dir * r + Vector3.UP * 1.9
			var down := space.intersect_ray(PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * 4.0, 1))
			if down.is_empty() or (down.normal as Vector3).y < 0.7:
				continue
			var feet: Vector3 = down.position
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = body
			q.transform.origin = feet + Vector3.UP * (body.height * 0.5 + 0.08)
			q.exclude = [player.get_rid()]
			if not space.intersect_shape(q, 1).is_empty():
				continue
			stood = true
			var eye := feet + Vector3.UP * Player.EYE_HEIGHT
			if eye.distance_to(middle) > Interactor.RANGE + 0.6:
				continue
			var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, middle, 1, [player.get_rid()]))
			if not wall.is_empty() and not it.is_ancestor_of(wall.collider) and (wall.position as Vector3).distance_to(middle) > maxf(it.use_size.x, it.use_size.z) * 0.75:
				continue
			seen = true
			if best < 1.3:
				continue
			var ask := NavigationPathQueryParameters3D.new()
			ask.map = map
			ask.start_position = from
			ask.target_position = feet
			ask.path_search_max_polygons = 0 # sin tope: de punta a punta del valle son miles
			var got := NavigationPathQueryResult3D.new()
			NavigationServer3D.query_path(ask, got)
			var path := got.path
			if not path.is_empty():
				best = minf(best, path[-1].distance_to(feet))
	if not stood:
		return "no hay dónde pararse al lado"
	if not seen:
		return "algo lo tapa desde todos lados"
	return "" if best < 1.3 else "no se llega caminando (queda a %.1f m)" % best

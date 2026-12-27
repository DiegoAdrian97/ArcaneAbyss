extends "res://tests/test_case.gd"
## Valle de Ceniza: ids required by the quests, navmesh reachability, spawners and entries.

const SCENE := "res://scenes/regions/valle.tscn"
const INTERACTS: Array[String] = ["espada_mesa", "muneco_practica", "cofre_ysra", "banco_rescoldo", "tablon",
	"fractura_primera_toque", "runa_hielo_atalaya", "herramientas_mina", "santuario_mudo_runa", "luz_cueva_1",
	"luz_cueva_2", "luz_cueva_3", "fisura_valle_1", "fisura_valle_2", "fisura_valle_3", "guarida_botin", "mastil_rayo_1", "mastil_rayo_2",
	"mastil_rayo_3", "tormenta_centro", "carga_caravana_1", "carga_caravana_2", "carga_caravana_3", "tumba_abierta_0_1", "tumba_abierta_0_4",
	"tumba_abierta_2_0", "tumba_abierta_2_3", "lapida_sin_nombre", "inscripcion_ermita_1", "inscripcion_ermita_2", "inscripcion_ermita_3",
	"altar_ermita", "badajo_mudo", "faro_rescoldo_1", "faro_rescoldo_2", "faro_rescoldo_3", "asedio_rescoldo", "corazon_fractura", "runa_gravedad_cueva", "runa_electricidad_torre", "cripta_portal",
	"nota_01", "nota_02", "nota_03", "nota_04", "nota_05", "nota_06", "pista_santuario", "pista_ermita",
	"pista_torre", "pista_tronco", "pista_reja", "pista_cuervos"]
const REACH: Array[String] = ["primera_fractura", "atalaya_rota", "cripta_fractura", "campamento_nara", "mina_vieja",
	"santuario_mudo", "cueva_luces", "rescoldo_plaza", "cruce", "salida_sur",
	"guarida_colmillo", "claro_rayo", "caravana_tobias", "camposanto", "ermita_hundida"]
const SPOTS: Array[String] = ["casa_ysra_cocina", "casa_ysra_cama", "rescoldo_plaza", "rescoldo_herreria",
	"rescoldo_herreria_catre", "rescoldo_puestos", "rescoldo_torre", "rescoldo_huerta", "rescoldo_pozo", "casa_ramon",
	"capilla_banco", "taberna_barra", "taberna_mesa", "salida_sur", "campamento_nara", "campamento_nara_fuego"]
const NPCS: Array[String] = ["ysra", "bram", "lio", "tobias", "nara", "guardia", "aldeano", "aldeana"]


func _collect(node: Node, xf: Transform3D, out: Dictionary) -> void:
	if node is Node3D:
		xf = xf * (node as Node3D).transform
	if node is Interactable:
		out.uids[String((node as Interactable).uid).trim_prefix("valle/")] = xf.origin
	if node is PuzzleGlyphs:
		out.uids["ermita_glifos"] = xf.origin
	if node is TriggerZone:
		out.reach[String((node as TriggerZone).reach_id)] = xf.origin + Vector3(0, 2, 0)
	if node is EnemySpawner:
		out.spawners[String((node as EnemySpawner).spawner_id)] = xf.origin
	if node is Npc:
		out.npcs[String((node as Npc).npc_id)] = xf.origin
	if node is Marker3D and node.is_in_group(&"spots"):
		out.spots[String(node.name)] = xf.origin
	if node is CollisionShape3D and node.get_parent() is StaticBody3D and (node as CollisionShape3D).shape is BoxShape3D:
		out.boxes.append([xf, ((node as CollisionShape3D).shape as BoxShape3D).size])
	for c in node.get_children():
		_collect(c, xf, out)


func test_valle() -> void:
	ok(ResourceLoader.exists(SCENE), "falta la escena: tools/mundo/build.sh")
	var region := (load(SCENE) as PackedScene).instantiate() as Region
	var found := {"uids": {}, "reach": {}, "spawners": {}, "npcs": {}, "spots": {}, "boxes": []}
	_collect(region, Transform3D.IDENTITY, found)
	for id in INTERACTS:
		ok(found.uids.has(id), "falta interactuable " + id)
	for id in REACH:
		ok(found.reach.has(id), "falta zona " + id)
	for id in SPOTS:
		ok(found.spots.has(id), "falta spot " + id)
	for id in NPCS:
		ok(found.npcs.has(id), "falta npc " + id)
	ok(found.spawners.size() >= 15, "pocos spawners")

	var data := (region.get_node(^"Terrain") as Terrain).data
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_cell_size(map, 0.4)
	NavigationServer3D.map_set_cell_height(map, 0.2)
	NavigationServer3D.map_set_active(map, true)
	var navs: Array[RID] = [] # la navegación viene en pedazos
	for piece: NavigationRegion3D in region.find_children("Navegacion*", "NavigationRegion3D", false, false):
		var nav := NavigationServer3D.region_create()
		NavigationServer3D.region_set_use_async_iterations(nav, false)
		NavigationServer3D.region_set_map(nav, map)
		NavigationServer3D.region_set_navigation_mesh(nav, piece.navigation_mesh)
		navs.append(nav)
	ok(not navs.is_empty(), "sin navegación")
	NavigationServer3D.map_force_update(map)

	for entry: StringName in [&"inicio", &"cripta", &"sur", &"cruce"]:
		var at := region.entry(entry).origin
		ok(absf(at.y - data.height_at(at.x, at.z)) < 0.6, "entrada fuera del piso: " + entry)
	var start := NavigationServer3D.map_get_closest_point(map, region.entry(&"inicio").origin)
	var targets: Dictionary = found.reach.duplicate()
	targets.merge(found.spots)
	targets.merge(found.spawners)
	for id in INTERACTS.slice(INTERACTS.find("fisura_valle_1"), INTERACTS.find("corazon_fractura") + 1):
		targets[id] = found.uids[id]
	for id: String in targets:
		var goal: Vector3 = targets[id]
		# map_get_path corta la búsqueda a los 4096 polígonos; el valle tiene muchos más.
		var query := NavigationPathQueryParameters3D.new()
		query.map = map
		query.start_position = start
		query.target_position = goal
		query.path_search_max_polygons = 0
		var result := NavigationPathQueryResult3D.new()
		NavigationServer3D.query_path(query, result)
		var path := result.path
		var flat := INF if path.is_empty() else Vector2(path[-1].x - goal.x, path[-1].z - goal.z).length()
		ok(flat < 3.5, "sin camino a %s (queda a %.1f m, corta en %s)" % [id, flat, "-" if path.is_empty() else str(path[-1].round())])
	for id: String in found.spawners:
		var at: Vector3 = found.spawners[id]
		for box: Array in found.boxes:
			var local: Vector3 = (box[0] as Transform3D).affine_inverse() * (at + Vector3.UP)
			var half: Vector3 = (box[1] as Vector3) * 0.5
			ok(absf(local.x) > half.x or absf(local.y) > half.y or absf(local.z) > half.z, "spawner dentro de geometría: " + id)
	for nav in navs:
		NavigationServer3D.free_rid(nav)
	NavigationServer3D.free_rid(map)
	region.free()

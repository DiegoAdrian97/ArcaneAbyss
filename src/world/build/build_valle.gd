extends RegionAssembler
## Assembles scenes/regions/valle.tscn (+ scenes/poi/*) from tools/mundo/out/valle. Re-runnable.

## suelo_bosque pasto_tierra sendero barro ceniza roca adoquin musgo
const LAYERS: Array[int] = [0, 1, 2, 3, 4, 5, 7, 11]


func build() -> void:
	begin("valle", LAYERS, 7)
	water([["Laguna", 0, "agua_rio"], ["AguaErmita", 1, "agua_pantano"]])

	var village := PoiRescoldo.new()
	village.kit = kit
	village.spots = spots
	var places := PoiValle.new()
	places.kit = kit
	places.spots = spots
	places.info = info
	places.roads = roads
	var pois: Array[Node3D] = [village.rescoldo(), village.casa_jugador(), places.puente(), places.cruce(),
		places.fractura(), places.atalaya(), places.cripta(), places.campamento(), places.mina(),
		places.santuario_mudo(), places.cueva(), places.ermita(), places.salida_sur(), places.caminos(), places.animales(),
		places.secretos(), places.encuentros(), places.guarida(), places.claro_rayo(), places.camposanto(),
		places.caravana(), places.rastros()]
	var far := PoiConfines.new()
	far.kit = kit
	far.spots = spots
	far.info = info
	far.roads = roads
	pois.append_array(far.lugares())
	pois.append(far.puentes())
	far.survey(pois)
	pois.append(far.patrullas(PoiConfines.GROUPS, "confin"))
	pois.append(far.detalles(78, 34.0))
	root.add_child(far.fauna([{"at": Vector2(-46, 24), "kind": "ciervo", "n": 4, "r": 12.0}, {"at": Vector2(120, 130), "kind": "ciervo", "n": 3, "r": 11.0},
		{"at": Vector2(-200, -80), "kind": "potro", "n": 4, "r": 14.0}, {"at": Vector2(200, 220), "kind": "ciervo", "n": 5, "r": 16.0},
		{"at": Vector2(300, 40), "kind": "toro", "n": 4, "r": 14.0}, {"at": Vector2(320, -190), "kind": "potro", "n": 5, "r": 20.0},
		{"at": Vector2(110, -256), "kind": "ciervo", "n": 4, "r": 14.0}, {"at": Vector2(-120, -248), "kind": "ciervo", "n": 4, "r": 12.0},
		{"at": Vector2(-190, 196), "kind": "potro", "n": 3, "r": 15.0}, {"at": Vector2(-306, 20), "kind": "ciervo", "n": 5, "r": 14.0},
		{"at": Vector2(40, 262), "kind": "toro", "n": 3, "r": 16.0}, {"at": Vector2(250, -76), "kind": "toro", "n": 3, "r": 8.0}] as Array[Dictionary]))

	var wake := PoiRescoldo.ysra_point(1.7, 1.2) # beside the bed, inside Ysra's house
	var ysra := PoiRescoldo.ysra_point(0.6, 1.0)
	entry("inicio", wake.x, wake.y, ysra.x, ysra.y)
	entry("cripta", 9, -181, 4, -150)
	entry("sur", 0, 350, -4, 300)
	entry("ciudad", 0, 350, -4, 300)
	entry("cruce", 19, 25, 12, -30)
	finish(pois)

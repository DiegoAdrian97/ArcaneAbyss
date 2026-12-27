extends RegionAssembler
## Assembles scenes/regions/ciudad.tscn (+ scenes/poi/*) from tools/mundo/out/ciudad. Re-runnable.

## suelo_bosque pasto_tierra sendero barro ceniza roca adoquin musgo
const LAYERS: Array[int] = [0, 1, 2, 3, 4, 5, 7, 11]
## Walkable spots away from roads, shrines and places; further out, harder. Nobody camps within 60 m of the wall.
const GROUPS := [
	[-124, -191, ["guardia_orden"], 5, 24, 26],
	[48, -210, ["invocador", "esbirro_oseo", "acechador"], 4, 24, 26],
	[34, -182, ["espectro_vacio", "acechador"], 4, 23, 25],
	[-65, -201, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 24, 26],
	[-134, -151, ["acechador"], 5, 23, 25],
	[-26, -217, ["adepto_circulo", "hechicero"], 4, 24, 26],
	[-104, -216, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 25, 27],
	[71, -188, ["espectro", "hechicero"], 4, 23, 25],
	[135, -105, ["espectro_vacio", "acechador"], 4, 23, 25],
	[178, 9, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 23, 25],
	[-174, 30, ["acechador"], 5, 22, 24],
	[-217, -162, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 26, 28],
	[178, -195, ["espectro", "hechicero"], 4, 27, 29],
	[154, -163, ["guardia_orden"], 5, 25, 27],
	[-190, -185, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[206, -28, ["espectro_vacio", "acechador"], 4, 25, 27],
	[177, -139, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 25, 27],
	[-207, -18, ["adepto_circulo", "hechicero"], 4, 24, 26],
	[141, -209, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 27, 29],
	[190, 46, ["espectro", "hechicero"], 4, 24, 26],
	[-186, -71, ["guardia_orden"], 5, 23, 25],
	[113, -138, ["invocador", "esbirro_oseo", "acechador"], 4, 23, 25],
	[-175, -33, ["espectro_vacio", "acechador"], 4, 22, 24],
	[-168, -163, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 25, 27],
	[214, -142, ["adepto_circulo", "hechicero"], 4, 27, 29],
	[204, 20, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 24, 26],
	[-217, 35, ["espectro", "hechicero"], 4, 24, 26],
	[103, -210, ["guardia_orden"], 5, 26, 28],
	[59, 165, ["espectro_vacio", "acechador"], 4, 24, 26],
	[-96, 206, ["acechador"], 5, 26, 28],
	[-78, 154, ["espectro", "hechicero"], 4, 24, 26],
	[34, 196, ["guardia_orden"], 5, 25, 27],
	[-41, 189, ["invocador", "esbirro_oseo", "acechador"], 4, 25, 27],
	[-133, 201, ["espectro_vacio", "acechador"], 4, 27, 29],
	[70, 192, ["espectro", "hechicero"], 4, 25, 27],
	[-131, 168, ["guardia_orden"], 5, 26, 28],
	[168, 174, ["espectro_vacio", "acechador"], 4, 28, 30],
	[-199, 113, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 26, 28],
	[162, 101, ["acechador"], 5, 26, 28],
	[166, 135, ["adepto_circulo", "hechicero"], 4, 27, 29],
	[-164, 153, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 26, 28],
	[-195, 153, ["espectro", "hechicero"], 4, 27, 29],
	[131, 201, ["guardia_orden"], 5, 28, 30],
	[-168, 117, ["invocador", "esbirro_oseo", "acechador"], 4, 25, 27],
	[217, 103, ["espectro_vacio", "acechador"], 4, 28, 30],
	[-159, 182, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 27, 29],
	[181, 74, ["acechador"], 5, 26, 28],
	[161, 203, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 28, 30],
	[-266, -16, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 27, 29],
	[-226, 216, ["acechador"], 5, 27, 29],
	[-213, -289, ["adepto_circulo", "hechicero"], 4, 26, 28],
	[333, 165, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 29, 31],
	[36, -261, ["espectro", "hechicero"], 4, 26, 28],
	[173, 308, ["guardia_orden"], 5, 29, 31],
	[280, 130, ["invocador", "esbirro_oseo", "acechador"], 4, 29, 31],
	[177, -327, ["espectro_vacio", "acechador"], 4, 26, 28],
	[-231, 311, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 27, 29],
	[254, -84, ["acechador"], 5, 29, 31],
	[-180, 305, ["adepto_circulo", "hechicero"], 4, 27, 29],
	[260, 208, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 29, 31],
	[-51, -328, ["espectro", "hechicero"], 4, 26, 28],
	[-264, -115, ["guardia_orden"], 5, 27, 29],
	[319, -219, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[109, 337, ["espectro_vacio", "acechador"], 4, 29, 31],
	[215, 231, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 29, 31],
	[-273, 116, ["acechador"], 5, 27, 29],
	[-331, 159, ["adepto_circulo", "hechicero"], 4, 27, 29],
	[-147, -338, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 26, 28],
	[-271, 191, ["espectro", "hechicero"], 4, 27, 29],
	[-102, -266, ["guardia_orden"], 5, 26, 28],
	[-232, -221, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[326, -151, ["espectro_vacio", "acechador"], 4, 29, 31],
	[88, 280, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 29, 31],
	[-39, -274, ["acechador"], 5, 26, 28],
	[-320, -236, ["adepto_circulo", "hechicero"], 4, 26, 28],
	[329, 93, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 29, 31],
	[-24, 318, ["espectro", "hechicero"], 4, 29, 31],
	[253, -23, ["guardia_orden"], 5, 29, 31],
	[-160, -251, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[125, -320, ["espectro_vacio", "acechador"], 4, 26, 28],
	[-178, 241, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 27, 29],
	[331, -72, ["acechador"], 5, 29, 31],
	[-270, -68, ["adepto_circulo", "hechicero"], 4, 27, 29],
	[-322, 209, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 27, 29],
	[-332, -29, ["espectro", "hechicero"], 4, 27, 29],
	[234, -202, ["guardia_orden"], 5, 26, 28],
	[-99, -340, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[-331, -76, ["espectro_vacio", "acechador"], 4, 27, 29],
	[229, 150, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 29, 31],
	[-325, -140, ["acechador"], 5, 27, 29],
	[204, -286, ["adepto_circulo", "hechicero"], 4, 26, 28],
	[304, 227, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 29, 31],
	[133, -256, ["espectro", "hechicero"], 4, 26, 28],
	[250, -320, ["guardia_orden"], 5, 26, 28],
	[329, -276, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[143, 270, ["espectro_vacio", "acechador"], 4, 29, 31],
	[-45, 275, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 29, 31],
	[-117, 252, ["acechador"], 5, 27, 29],
	[-268, -178, ["adepto_circulo", "hechicero"], 4, 26, 28],
	[-194, -338, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 26, 28],
	[-332, 110, ["espectro", "hechicero"], 4, 27, 29],
	[262, -145, ["guardia_orden"], 5, 29, 31],
	[199, -238, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[61, 336, ["espectro_vacio", "acechador"], 4, 29, 31],
	[-322, -189, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 26, 28],
]


func build() -> void:
	begin("ciudad", LAYERS, 21)
	water([["Laguna", 0, "agua_rio"], ["LagoEspejo", 1, "agua_rio"], ["Termas", 2, "agua_rio"]])
	var town := PoiComercios.new()
	town.kit = kit
	town.spots = spots
	town.info = info
	var around := PoiAnillo.new()
	around.kit = kit
	around.spots = spots
	around.info = info
	around.roads = roads
	around.groups = GROUPS
	var pois: Array[Node3D] = [town.murallas(), town.barrios(), town.gremios(), town.plaza(), town.mercado(), town.comercios(), town.explanada(), town.vida()]
	pois.append_array(around.pasos())
	pois.append_array([around.puente_oeste(), around.grietas(), around.control_norte(), around.cantera(), around.fortin(), around.parador(),
		around.callados(), around.aguja_caida(), around.granja(), around.observatorio(), around.nido(), around.caminos_agujas(), around.encuentros_agujas()])
	pois.append_array(around.lugares())
	var far := PoiConfinesAgujas.new()
	far.kit = kit
	far.spots = spots
	far.info = info
	far.roads = roads
	far.level = Vector2i(21, 33)
	far.stone = true
	far.closed = [Vector3(0, 0, 124), Vector3(60, -60, 74), Vector3(60, 60, 72), Vector3(-55, 58, 68), Vector3(-55, -58, 70)] as Array[Vector3]
	pois.append_array(far.lugares())
	pois.append(far.puentes())
	pois.append(town.gente()) # last: the walls and halls already say where people stand

	far.survey(pois)
	pois.append(far.patrullas(PoiConfinesAgujas.FAR_GROUPS, "lejos"))
	pois.append(far.detalles(140, 36.0))
	root.add_child(far.fauna([{"at": Vector2(-230, 120), "kind": "ciervo", "n": 4, "r": 13.0}, {"at": Vector2(60, -214), "kind": "ciervo", "n": 3, "r": 10.0},
		{"at": Vector2(-250, -100), "kind": "potro", "n": 3, "r": 13.0}, {"at": Vector2(-330, 0), "kind": "ciervo", "n": 4, "r": 12.0},
		{"at": Vector2(150, 330), "kind": "potro", "n": 5, "r": 18.0}, {"at": Vector2(-160, 330), "kind": "ciervo", "n": 5, "r": 14.0},
		{"at": Vector2(330, -40), "kind": "ciervo", "n": 4, "r": 12.0}, {"at": Vector2(326, 84), "kind": "toro", "n": 3, "r": 10.0},
		{"at": Vector2(-340, 196), "kind": "ciervo", "n": 5, "r": 14.0}, {"at": Vector2(90, -440), "kind": "ciervo", "n": 4, "r": 16.0},
		{"at": Vector2(-300, -372), "kind": "ciervo", "n": 4, "r": 12.0}, {"at": Vector2(340, -430), "kind": "potro", "n": 4, "r": 15.0},
		{"at": Vector2(250, 460), "kind": "ciervo", "n": 5, "r": 16.0}, {"at": Vector2(-450, 330), "kind": "potro", "n": 4, "r": 16.0},
		{"at": Vector2(210, -396), "kind": "toro", "n": 3, "r": 12.0}] as Array[Dictionary]))

	entry("inicio", 0, -509, 0, -360)
	entry("puerta_norte", 0, -509, 0, -360)
	entry("marjal", -504, 14, -360, 8)
	entry("cordillera", 504, -14, 360, -8)
	entry("ciudad", 0, -28, 0, 0)
	entry("pozo", 0, -24, 0, -60)
	finish(pois)

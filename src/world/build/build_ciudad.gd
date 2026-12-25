extends RegionAssembler
## Assembles scenes/regions/ciudad.tscn (+ scenes/poi/*) from tools/mundo/out/ciudad. Re-runnable.

## suelo_bosque pasto_tierra sendero barro ceniza roca adoquin musgo
const LAYERS: Array[int] = [0, 1, 2, 3, 4, 5, 7, 11]
## Walkable spots away from roads, shrines and places; further out, harder.
const GROUPS := [
	[-73, -138, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 21, 23],
	[85, -131, ["acechador"], 5, 21, 23],
	[19, -136, ["adepto_circulo", "hechicero"], 4, 20, 22],
	[-27, -156, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 21, 23],
	[56, -131, ["espectro", "hechicero"], 4, 21, 23],
	[-124, -191, ["guardia_orden"], 5, 24, 26],
	[48, -210, ["invocador", "esbirro_oseo", "acechador"], 4, 24, 26],
	[34, -182, ["espectro_vacio", "acechador"], 4, 23, 25],
	[-65, -201, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 24, 26],
	[-134, -151, ["acechador"], 5, 23, 25],
	[-26, -217, ["adepto_circulo", "hechicero"], 4, 24, 26],
	[-104, -216, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 25, 27],
	[71, -188, ["espectro", "hechicero"], 4, 23, 25],
	[-98, -95, ["guardia_orden"], 5, 20, 22],
	[-97, -123, ["invocador", "esbirro_oseo", "acechador"], 4, 21, 23],
	[135, -105, ["espectro_vacio", "acechador"], 4, 23, 25],
	[178, 9, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 23, 25],
	[-174, 30, ["acechador"], 5, 22, 24],
	[103, -83, ["adepto_circulo", "hechicero"], 4, 21, 23],
	[-217, -162, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 26, 28],
	[178, -195, ["espectro", "hechicero"], 4, 27, 29],
	[154, -163, ["guardia_orden"], 5, 25, 27],
	[-190, -185, ["invocador", "esbirro_oseo", "acechador"], 4, 26, 28],
	[206, -28, ["espectro_vacio", "acechador"], 4, 25, 27],
	[177, -139, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 25, 27],
	[140, -18, ["acechador"], 5, 22, 24],
	[-207, -18, ["adepto_circulo", "hechicero"], 4, 24, 26],
	[141, -209, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 27, 29],
	[190, 46, ["espectro", "hechicero"], 4, 24, 26],
	[-186, -71, ["guardia_orden"], 5, 23, 25],
	[113, -138, ["invocador", "esbirro_oseo", "acechador"], 4, 23, 25],
	[-175, -33, ["espectro_vacio", "acechador"], 4, 22, 24],
	[-168, -163, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 25, 27],
	[126, -66, ["acechador"], 5, 22, 24],
	[214, -142, ["adepto_circulo", "hechicero"], 4, 27, 29],
	[204, 20, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 24, 26],
	[-217, 35, ["espectro", "hechicero"], 4, 24, 26],
	[103, -210, ["guardia_orden"], 5, 26, 28],
	[136, 10, ["invocador", "esbirro_oseo", "acechador"], 4, 21, 23],
	[59, 165, ["espectro_vacio", "acechador"], 4, 24, 26],
	[18, 137, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 22, 24],
	[-96, 206, ["acechador"], 5, 26, 28],
	[-60, 123, ["adepto_circulo", "hechicero"], 4, 22, 24],
	[-84, 102, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 22, 24],
	[-78, 154, ["espectro", "hechicero"], 4, 24, 26],
	[34, 196, ["guardia_orden"], 5, 25, 27],
	[-41, 189, ["invocador", "esbirro_oseo", "acechador"], 4, 25, 27],
	[-133, 201, ["espectro_vacio", "acechador"], 4, 27, 29],
	[-43, 155, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 23, 25],
	[46, 131, ["acechador"], 5, 22, 24],
	[-123, 102, ["adepto_circulo", "hechicero"], 4, 23, 25],
	[88, 101, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 22, 24],
	[70, 192, ["espectro", "hechicero"], 4, 25, 27],
	[-131, 168, ["guardia_orden"], 5, 26, 28],
	[115, 88, ["invocador", "esbirro_oseo", "acechador"], 4, 24, 26],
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
	[121, 114, ["adepto_circulo", "hechicero"], 4, 25, 27],
	[161, 203, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 28, 30],
]


func build() -> void:
	begin("ciudad", LAYERS, 21)
	water()
	var town := PoiCiudad.new()
	town.kit = kit
	town.spots = spots
	town.info = info
	var around := PoiAfueras.new()
	around.kit = kit
	around.spots = spots
	around.info = info
	around.roads = roads
	around.groups = GROUPS
	var pois: Array[Node3D] = [town.murallas(), town.barrios(), town.gremios(), town.plaza(), town.mercado(), town.explanada()]
	pois.append_array(around.pasos())
	pois.append_array([around.puente_oeste(), around.grietas(), around.control_norte(), around.cantera(), around.fortin(), around.parador(),
		around.callados(), around.aguja_caida(), around.granja(), around.observatorio(), around.nido(), around.caminos_agujas(), around.encuentros_agujas()])
	pois.append(town.gente()) # last: the walls and halls already say where people stand

	entry("inicio", 0, -221, 0, -100)
	entry("puerta_norte", 0, -221, 0, -100)
	entry("marjal", -220, 8, -100, 0)
	entry("cordillera", 220, -8, 100, 0)
	entry("ciudad", 0, -28, 0, 0)
	entry("pozo", 0, -24, 0, -60)
	finish(pois)

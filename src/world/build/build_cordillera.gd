extends RegionAssembler
## Assembles scenes/regions/cordillera.tscn (+ scenes/poi/cordillera_*) from tools/mundo/out/cordillera.
## Después de tools/mundo/terreno.py cordillera y tools/arte/cordillera.py.

## suelo_bosque pasto_tierra sendero barro ceniza roca adoquin musgo → nieve, hielo y roca helada
const LAYERS: Array[int] = [8, 8, 2, 9, 8, 10, 9, 14]
const TECHO := 200.0 ## la cumbre pasa los 128 m: la malla de caminar por defecto corta a los 90


func build() -> void:
	begin("cordillera", LAYERS, 33)
	water()
	var rio := root.get_node(^"Agua/Rio") as MeshInstance3D
	rio.mesh.surface_set_material(0, kit.material("agua_hielo"))
	var places := PoiCordillera.new()
	places.kit = kit
	places.spots = spots
	places.info = info
	places.roads = roads
	var pois := places.todo()
	entry("inicio", -40, 160, -40, 60)
	entry("ciudad", -234, -14, -180, 0)
	entry("cordillera", -234, -14, -180, 0)
	finish(pois)


func _bake_tile(source: NavigationMeshSourceGeometryData3D, box: AABB) -> NavigationMesh:
	box.size.y = TECHO
	return super(source, box)

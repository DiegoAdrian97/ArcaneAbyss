extends RefCounted
## Comprobación de instalación. Usa las mismas rutas res:// que el mapa del jugador.
const Tiles = preload("res://src/ui/map_tiles.gd")


static func _valid(path: String, side: int) -> bool:
	var tex := ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
	if tex == null or tex.get_width() != side or tex.get_height() != side:
		push_error("Mapa ausente o de tamaño incorrecto: %s (esperado %dx%d)" % [path, side, side])
		return false
	return true


static func verify() -> bool:
	if not _valid(Tiles.CONTINENT, 4096):
		return false
	for count: int in [4, 16]:
		var pattern := Tiles.REGIONS if count == 4 else Tiles.SECTORS
		for z in count:
			for x in count:
				if not _valid(pattern % [x, z], 2048 if count == 4 else 1024):
					return false
	print("MAP_PACKAGE_OK 273/273")
	return true

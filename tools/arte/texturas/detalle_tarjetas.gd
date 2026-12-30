extends SceneTree
## Ejecutar desde la raíz con Godot --headless --script tools/arte/texturas/detalle_tarjetas.gd
## RG = normal tangente, B = rugosidad lineal. Nunca se genera durante una partida.
func _initialize() -> void:
	for base: String in ["assets/models/caras/pelo_atlas", "assets/models/caras/pestanas_atlas", "assets/textures/nat/pasto_albedo"]:
		var src := Image.load_from_file(base + ".png")
		if src == null or src.is_empty():
			quit(1)
			return
		var grass := base.ends_with("pasto_albedo")
		if src.get_width() > 512:
			src.resize(512, 512, Image.INTERPOLATE_LANCZOS)
		var w := src.get_width()
		var h := src.get_height()
		var out := Image.create(w, h, false, Image.FORMAT_RGB8)
		for y in h:
			for x in w:
				var c := src.get_pixel(x, y)
				var u := slope(c, src.get_pixel(maxi(0,x-1), y), src.get_pixel(mini(w-1,x+1), y))
				var v := slope(c, src.get_pixel(x, maxi(0,y-1)), src.get_pixel(x, mini(h-1,y+1)))
				var n := Vector3(-u, v, 0.65 if grass else 0.85).normalized()
				var rough := (0.90 if grass else 0.66) - 0.19 * c.r
				out.set_pixel(x, y, Color(0.5 + 0.5*n.x, 0.5 + 0.5*n.y, rough))
		var dest := base.get_basename().trim_suffix("_albedo") + "_detalle.png"
		if out.save_png(dest) != OK:
			quit(1)
			return
		print(dest, " ", out.get_size())
	quit()

## Sin muestras del fondo transparente: no aparecen costuras alrededor del recorte.
static func slope(c: Color, a: Color, b: Color) -> float:
	# En las pestañas el único canal con forma es la cobertura.
	return c.a * ((b.r-c.r)*b.a + (c.r-a.r)*a.a + 0.32*(b.a-a.a))

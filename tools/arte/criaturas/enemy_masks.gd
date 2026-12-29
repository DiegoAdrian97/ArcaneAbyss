extends SceneTree
## godot --headless -s tools/arte/criaturas/enemy_masks.gd
## Máscaras neutras para teñir las grietas sin modificar los atlas originales.
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/enemy_masks")
	for species in ["acechador","guardian","espectro","hechicero","invocador","esbirro_oseo","adepto_circulo","fiera","toro"]:
		var path := "res://assets/models/chars/%s_emis.png"%species
		if not FileAccess.file_exists(path):
			continue
		var img := Image.load_from_file(path)
		if img.get_width()>1024:
			img.resize(1024,1024,Image.INTERPOLATE_LANCZOS)
		img.convert(Image.FORMAT_RGB8)
		var pixels := img.get_data()
		var mono := PackedByteArray()
		mono.resize(img.get_width()*img.get_height())
		for i in mono.size():
			var k := i*3
			mono[i] = maxi(pixels[k],maxi(pixels[k+1],pixels[k+2]))
		var mask := Image.create_from_data(img.get_width(),img.get_height(),false,Image.FORMAT_L8,mono)
		mask.generate_mipmaps()
		var result := ResourceSaver.save(ImageTexture.create_from_image(mask),"res://assets/enemy_masks/%s.res"%species,ResourceSaver.FLAG_COMPRESS)
		if result != OK:
			quit(1)
			return
	quit()

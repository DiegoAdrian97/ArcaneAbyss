extends Node3D
var tag := Label3D.new()
var bar := Sprite3D.new()
var image := Image.create(160,10,false,Image.FORMAT_RGBA8)
var texture: ImageTexture
func _ready() -> void:
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 32
	tag.outline_size = 8
	tag.pixel_size = 0.0025
	tag.position.y = 2.25
	tag.visibility_range_end = 65
	add_child(tag)
	image.fill(Color("15202c"))
	texture = ImageTexture.create_from_image(image)
	bar.texture = texture
	bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bar.pixel_size = 0.0075
	bar.position.y = 2.08
	bar.visibility_range_end = 65
	add_child(bar)
func update_info(caption: String,hp: float,pvp: bool) -> void:
	tag.text = caption
	tag.modulate = Color("ff5757") if pvp else Color("c7e9df")
	image.fill(Color("15202c"))
	image.fill_rect(Rect2i(1,1,roundi(158*clampf(hp,0,1)),8),Color("e34444") if pvp else Color("45ac91"))
	texture.update(image)

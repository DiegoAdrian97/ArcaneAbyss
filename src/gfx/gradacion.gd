class_name Gradacion
extends RefCounted
## Etalonaje de cine: una tabla de color 3D por región y momento del día. Tiñe sombras, medios y luces por separado
## (lo que saturación y contraste no pueden) sin mover el negro ni el blanco.

const SIZE := 17
const STEPS := 4 ## escalones entre día y noche
const NIGHT := [Color("4a5f9c"), Color("6f7fae"), Color("a9bbe6")]
## región o estrato -> [sombras, medios, luces, fuerza]
const LOOKS := {
	&"valle": [Color("4f6a78"), Color("8a8468"), Color("e8c48c"), 0.30],
	&"ciudad": [Color("5a5488"), Color("85808c"), Color("ecd2a4"), 0.30],
	&"marjal": [Color("41604f"), Color("7f8a5c"), Color("cfd49a"), 0.36],
	&"cordillera": [Color("4a6a98"), Color("7f92a8"), Color("dbeaf6"), 0.32],
	&"abismo": [Color("5a3f92"), Color("86709c"), Color("e2b8f2"), 0.36],
	&"desierto_cristal": [Color("6a5a78"), Color("9a8468"), Color("ffd49a"), 0.32],
	&"cumbres_eternas": [Color("46649a"), Color("7c90ac"), Color("e0eefa"), 0.32],
	&"pantano_almas": [Color("3f6450"), Color("7a8a60"), Color("c4d8a0"), 0.36],
	&"archipielago": [Color("4a7090"), Color("86949a"), Color("f0e4c0"), 0.30],
	&"calcinadas": [Color("70403c"), Color("94725c"), Color("ffb870"), 0.36],
	&"sumergido": [Color("2f6a80"), Color("6a9294"), Color("b8f0e4"), 0.36],
	&"dimension_vacio": [Color("5a3c96"), Color("846a9e"), Color("dcb4fa"), 0.36],
	&"cripta": [Color("3f5f66"), Color("85796a"), Color("f0b878"), 0.36],
	&"estrato_1": [Color("4a5a80"), Color("857a74"), Color("eec08a"), 0.32],
	&"estrato_2": [Color("3f6a5a"), Color("7a8a66"), Color("cfe09a"), 0.34],
	&"estrato_3": [Color("3f6aa0"), Color("7a90a8"), Color("cfeaff"), 0.34],
	&"estrato_4": [Color("7a3f3a"), Color("96745c"), Color("ffc27a"), 0.36],
	&"estrato_5": [Color("5c3a94"), Color("84689c"), Color("eab2ff"), 0.38],
}

static var _made: Dictionary = {}


## `noche` de 0 a 1. null si el lugar no tiene un color propio.
static func tabla(id: StringName, noche: float) -> Texture3D:
	if not LOOKS.has(id):
		return null
	var step := roundi(clampf(noche, 0.0, 1.0) * STEPS)
	var key := "%s/%d" % [id, step]
	if not _made.has(key):
		_made[key] = _build(id, float(step) / STEPS)
	return _made[key]


## Color de salida para uno de entrada (sRGB, después del mapeo de tonos).
static func color(c: Color, id: StringName, noche: float) -> Color:
	var look: Array = LOOKS[id]
	var l := c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722
	var dark := (1.0 - l) * (1.0 - l)
	var bright := l * l
	var tint := Color.BLACK
	for part: Array in [[0, dark], [1, 1.0 - dark - bright], [2, bright]]:
		var t := (look[part[0]] as Color).lerp(NIGHT[part[0]], noche * 0.6)
		var own := t.r * 0.2126 + t.g * 0.7152 + t.b * 0.0722
		tint += Color(t.r / own, t.g / own, t.b / own) * float(part[1])
	var force: float = look[3] * (1.0 - smoothstep(0.82, 1.0, l)) # el blanco queda blanco
	return Color(clampf(c.r * lerpf(1.0, tint.r, force), 0.0, 1.0), clampf(c.g * lerpf(1.0, tint.g, force), 0.0, 1.0),
		clampf(c.b * lerpf(1.0, tint.b, force), 0.0, 1.0))


static func _build(id: StringName, noche: float) -> ImageTexture3D:
	var slices: Array[Image] = []
	for b in SIZE:
		var img := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBH)
		for g in SIZE:
			for r in SIZE:
				img.set_pixel(r, g, color(Color(r, g, b) / float(SIZE - 1), id, noche))
		slices.append(img)
	var out := ImageTexture3D.new()
	out.create(Image.FORMAT_RGBH, SIZE, SIZE, SIZE, false, slices)
	return out

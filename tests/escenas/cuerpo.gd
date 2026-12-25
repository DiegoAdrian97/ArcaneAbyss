extends Node3D
## Vestidor para capturas: gd shot res://tests/escenas/cuerpo.tscn out.png 30 1600x700 lista="nada,tunica_0,botica_negra" [giro=30] [clip=montado] [armas=true]
## Cada entrada: nada | familia_nivel (piezas sueltas) | id de conjunto. fp=true mira hacia abajo en primera persona.

var lista := "nada"
var giro := 20.0
var clip := "idle"
var armas := false
var fp := false
var alto := 0.0 ## acercar: alto visible en metros (0 = cuerpo entero)
var centro := 0.95

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1a1b22")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8a8ea0")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	for l: Array in [[Vector3(-35, 150, 0), 1.9, "ffe2c0"], [Vector3(-10, 225, 0), 0.6, "a8c0ff"], [Vector3(-30, -20, 0), 1.0, "b0b8ff"]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = l[0]
		sun.light_energy = l[1]
		sun.light_color = Color(str(l[2]))
		add_child(sun)
	var names := lista.split(",")
	var cols := mini(names.size(), 6)
	var rows := ceili(names.size() / float(cols))
	for i in names.size():
		var body := PlayerBody.new()
		add_child(body)
		body.position = Vector3((i % cols - (cols - 1) / 2.0) * 1.05, -(i / cols) * 2.0, 0)
		body.rotation_degrees.y = 180.0 + giro # el modelo mira a -Z; la cámara mira hacia -Z
		body.show_weapons(armas)
		body.dress(_outfit(names[i]))
		body.play(StringName(clip))
		body.first_person = fp
	var cam := Camera3D.new()
	add_child(cam)
	if fp:
		cam.position = Vector3(0, 1.62, 0)
		cam.rotation_degrees = Vector3(-78, 180.0 + giro, 0)
		cam.rotation_degrees.y = giro + 180.0
		cam.fov = 75
	else:
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		var aspect := get_viewport().get_visible_rect().size.aspect()
		cam.size = maxf(2.0 * rows, cols * 1.05 / aspect)
		cam.position = Vector3(0, centro - (rows - 1), 6)
		if alto > 0.0:
			cam.size = alto
	cam.make_current()

func _outfit(what: String) -> Dictionary:
	var out := {}
	if what == "nada":
		return out
	var ids: Array = []
	var col := Database.get_def(&"collection", StringName(what)) as CollectionDefinition
	if col:
		ids = col.pieces
	else:
		var fam := what.get_slice("_", 0)
		var n := what.get_slice("_", 1).to_int()
		ids = [StringName("%s_cabeza_%d" % [fam, n]), StringName("%s_torso_%d" % [fam, n])]
		for slot_id: String in ["manos", "piernas", "botas"]:
			ids.append(StringName("%s_%s_%d" % [fam, slot_id, n - n % 2]))
	for id: StringName in ids:
		var it := LootService.make_item(id, 10, &"conjunto" if col else &"comun")
		var d := it.definition()
		if d.slot != &"":
			out[d.slot] = it
	return out

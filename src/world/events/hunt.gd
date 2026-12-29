extends Mission
## H06. Un rastro que serpentea, dos rastros falsos, sangre y ramas rotas, y una bestia que huye una vez.

const TRAIL: Array[Vector2] = [Vector2(-150, 40), Vector2(-158, 33), Vector2(-167, 34), Vector2(-175, 27), Vector2(-176, 17),
	Vector2(-184, 11), Vector2(-194, 12), Vector2(-201, 4), Vector2(-199, -6), Vector2(-204, -15), Vector2(-214, -18), Vector2(-220, -27)]
## [desde qué huella se abre, hacia dónde]
const FALSE_TRAILS: Array = [[3, Vector2(-5, 4)], [7, Vector2(-6, -1)]]
const FLIGHT: Array[Vector2] = [Vector2(-228, -34), Vector2(-226, -44), Vector2(-234, -52), Vector2(-232, -62)]
const BEAST := "Garra de Bronce"
const SEEN := 3

static var _print: Mesh
static var _blood: Mesh
static var _print_skin: Material
static var _blood_skin: Material
var _marks: Array[Node3D] = []
var _lies: Array = []
var _beast: Enemy
var _told := [false, false]

func site() -> Vector2:
	return TRAIL[0]

func _state() -> Dictionary:
	var d := Jobs.state()
	if not d.has(&"at"):
		d[&"at"] = 0
		d[&"fled"] = false
		d[&"hp"] = 100
	return d

## Huellas del rastro en curso: el de ida o, si ya huyó, el de la sangre.
func path() -> Array[Vector2]:
	return FLIGHT if _state()[&"fled"] else TRAIL

func build() -> void:
	if _print == null:
		_print = Props.mesh("huella_bestia")
		_blood = Props.mesh("sangre")
		_print_skin = Props.material(Color("2a1a10"), 0.0)
		_blood_skin = Props.material(Color("8e0c0c"), 0.6)
	for mark in _marks:
		mark.queue_free()
	_marks.clear()
	var route := path()
	for i in route.size():
		var prev := route[i - 1] if i > 0 else route[i] + Vector2(8, 6)
		var bleeding: bool = _state()[&"fled"] or i % 3 == 2
		var mark := _track(route[i], route[i] - prev, bleeding)
		if i % 4 == 1: # ramas quebradas al costado
			var twig := Props.model("tronco_caido", Vector3(1.2, 0.3, 0.3), Color("4a3320"))
			twig.scale = Vector3.ONE * 0.35
			mark.add_child(twig)
			twig.position = Vector3(1.0, 0, 0)
		_marks.append(mark)
	if _lies.is_empty():
		for lie: Array in FALSE_TRAILS:
			var list: Array[Node3D] = []
			for k in range(1, 4):
				var at: Vector2 = TRAIL[lie[0]] + (lie[1] as Vector2) * k
				list.append(_track(at, lie[1], false))
			_lies.append(list)

func _track(at: Vector2, heading: Vector2, bleeding: bool) -> Node3D:
	var mark := Node3D.new()
	for side: float in [-0.18, 0.18]:
		var print_mesh := MeshInstance3D.new()
		print_mesh.mesh = _print
		print_mesh.material_override = _print_skin
		print_mesh.position = Vector3(side, 0.03, side * 1.2)
		mark.add_child(print_mesh)
	if bleeding:
		var drop := MeshInstance3D.new()
		drop.mesh = _blood
		drop.material_override = _blood_skin
		drop.position = Vector3(0.45, 0.03, 0.2)
		mark.add_child(drop)
	put(mark, ground(at))
	mark.rotation.y = atan2(-heading.x, -heading.y)
	return mark

func tick(delta: float, p: Player) -> void:
	var d := _state()
	var route := path()
	var i := int(d[&"at"])
	if is_instance_valid(_beast):
		target = _beast.global_position
		var ratio := _beast.combatant.health / _beast.combatant.max_health()
		bar = ratio
		if _beast.is_dead():
			Jobs.complete()
		elif not d[&"fled"] and ratio <= 0.5:
			d[&"fled"] = true
			d[&"hp"] = maxi(1, roundi(ratio * 100.0))
			d[&"at"] = 0
			EnemyFx.burst(self, _beast.global_position + Vector3.UP, Color(0.3, 0.2, 0.15), 40, 4.0)
			_beast.queue_free()
			_beast = null
			bar = -1.0
			build()
			say(BEAST, "La bestia ruge y escapa herida. Seguí la sangre.", 5.0)
		else:
			objective = "Derribá a la " + BEAST
		return
	bar = -1.0
	if i >= route.size():
		_beast = foe(&"fiera_monte", floor_at(ground(route[-1]) + Vector3(-5, 0, -3)), true, BEAST)
		if _beast:
			_beast.model.scale *= 1.45
			_beast.combatant.health = _beast.combatant.max_health() * float(d[&"hp"]) / 100.0
			_beast.engage(GameSession.player_combatant())
		return
	for k in _marks.size():
		_marks[k].visible = k < i + SEEN
	for n in _lies.size():
		var from: int = FALSE_TRAILS[n][0]
		var open: bool = not d[&"fled"] and i > from
		for mark: Node3D in _lies[n]:
			mark.visible = open
		if open and not _told[n] and p.global_position.distance_to((_lies[n][2] as Node3D).global_position) < 2.5:
			_told[n] = true
			say("Vos", "Rastro viejo: ni sangre ni ramas rotas. Por acá no fue.")
	target = ground(route[i])
	objective = ("Seguí la sangre" if d[&"fled"] else "Seguí el rastro") + " · %d/%d" % [i, route.size()]
	if p.global_position.distance_to(target) < 3.0:
		d[&"at"] = i + 1
		AudioService.play(&"recoger")

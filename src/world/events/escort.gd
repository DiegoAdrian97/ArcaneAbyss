extends Mission
## H04. La caravana recorre el camino del este (unos 380 m), frena si la dejás y sufre tres emboscadas.

const ROAD: Array[Vector2] = [Vector2(112, -6), Vector2(138, -2), Vector2(168, -8), Vector2(204, -26), Vector2(240, -48), Vector2(276, -62),
	Vector2(286, -10), Vector2(274, 50), Vector2(256, 96), Vector2(262, 142)]
const AMBUSH: Array = [[0.22, ["bandolero", "bandolera", "bandolero"]], [0.52, ["fiera_monte", "fiera_monte", "acechador"]],
	[0.8, ["bandolero", "bruto_camino", "bandolera", "hechicero"]]]
const PACE := 2.3
const LEASH := 14.0

var _cart: Node3D
var _horse: MountLook
var _tag: Label3D
var _moving := false

static func length() -> float:
	var total := 0.0
	for i in ROAD.size() - 1:
		total += ROAD[i].distance_to(ROAD[i + 1])
	return total

## Punto del camino a `dist` metros del inicio y hacia dónde sigue.
static func along(dist: float) -> Array:
	var left := dist
	for i in ROAD.size() - 1:
		var seg := ROAD[i].distance_to(ROAD[i + 1])
		if left <= seg or i == ROAD.size() - 2:
			var dir := (ROAD[i + 1] - ROAD[i]) / seg
			return [ROAD[i] + dir * clampf(left, 0.0, seg), dir]
		left -= seg
	return [ROAD[0], Vector2.RIGHT]

func site() -> Vector2:
	return ROAD[0]

func _state() -> Dictionary:
	var d := Jobs.state()
	if not d.has(&"dist"):
		d[&"dist"] = 0
		d[&"hp"] = 100
		d[&"ambush"] = 0
		d[&"going"] = false
	return d

func build() -> void:
	var d := _state()
	d[&"ambush"] = int(d.get(&"cleared", 0)) # una emboscada a medias vuelve a saltar
	_cart = Node3D.new()
	add_child(_cart)
	var wagon := Props.model("carro", Vector3(2.0, 1.2, 3.0), Color("6a4a2a"))
	_cart.add_child(wagon)
	_horse = MountLook.make(&"caballo")
	_cart.add_child(_horse)
	_horse.position = Vector3(0, 0, -2.8)
	_tag = sign_over(_cart, "", 2.8)
	_place()

func _place() -> void:
	var here := along(float(_state()[&"dist"]))
	_cart.global_position = ground(here[0])
	var dir: Vector2 = here[1]
	_cart.rotation.y = atan2(-dir.x, -dir.y)

func tick(delta: float, p: Player) -> void:
	var d := _state()
	target = _cart.global_position
	var gap := p.global_position.distance_to(target)
	if not d[&"going"]:
		objective = "Andá hasta la caravana"
		if gap < 6.0:
			d[&"going"] = true
			say("Carretero", "Al fin. Vamos al embarcadero del sur. No te me alejes.")
		return
	var left := alive()
	if left == 0:
		d[&"cleared"] = d[&"ambush"]
	_moving = left == 0 and gap < LEASH
	if _moving:
		d[&"dist"] = float(d[&"dist"]) + PACE * delta
		_place()
	_horse.gait(PACE if _moving else 0.0, delta)
	var done := float(d[&"dist"]) / length()
	var n := int(d[&"ambush"])
	if n < AMBUSH.size() and done >= float(AMBUSH[n][0]):
		d[&"ambush"] = n + 1
		var list: Array = AMBUSH[n][1]
		for i in list.size():
			var a := TAU * i / list.size() + n
			foe(StringName(list[i]), floor_at(target + Vector3(cos(a), 0, sin(a)) * 13.0), i == 0 and n == 2)
		say("Carretero", ["¡Bandidos! ¡Cubrime!", "¡Fieras! ¡Los caballos se vuelven locos!", "¡Otra vez! ¡Esta es la banda entera!"][n])
	if left > 0:
		d[&"hp"] = maxf(0.0, float(d[&"hp"]) - press(target, 4.0) * delta * 1.4)
		if int(_cart.get_meta(&"hurt", 0)) == 0 and float(d[&"hp"]) < 50.0:
			_cart.set_meta(&"hurt", 1)
			say("Carretero", "¡Me están rompiendo la carga!")
	bar = float(d[&"hp"]) / 100.0
	_tag.text = "Caravana · %d %%" % ceili(float(d[&"hp"]))
	objective = ("Defendé la caravana · quedan %d" % left if left > 0 else
		("La caravana te espera" if not _moving else "Escoltá la caravana · %d m" % maxi(0, roundi(length() - float(d[&"dist"])))))
	if d[&"hp"] <= 0.0:
		Market.caravan(false)
		Jobs.fail("Perdimos la caravana")
	elif done >= 1.0 and left == 0:
		Market.caravan(true)
		Jobs.complete(int(d[&"hp"]) * 2)

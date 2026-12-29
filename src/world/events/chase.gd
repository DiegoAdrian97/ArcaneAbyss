extends Mission
## H05. El ladrón corre una vuelta larga entre cercas y cajones, tira barriles, se cansa y se puede atajar.

const ROUTE: Array[Vector2] = [Vector2(-46, 24), Vector2(-20, 4), Vector2(10, -6), Vector2(44, -26), Vector2(58, -56), Vector2(38, -86),
	Vector2(6, -92), Vector2(-24, -78), Vector2(-52, -56), Vector2(-66, -24), Vector2(-60, 8), Vector2(-38, 30), Vector2(-6, 30),
	Vector2(24, 24), Vector2(52, 8), Vector2(74, -6), Vector2(96, -14), Vector2(122, -14), Vector2(135, -25)]
const TIRED := 45.0
const LOST := 45.0

var _thief: Passerby
var _going := false
var _time := 0.0
var _drop_in := 6.0
var _far := 0.0
var _junk: Array[Node3D] = []

## Velocidad del ladrón: entero al principio, pica si lo apurás, se funde a los 45 s.
static func pace(time: float, gap: float) -> float:
	if time >= TIRED:
		return maxf(2.8, 4.4 - (time - TIRED) * 0.08)
	return 6.2 if gap < 5.0 else 4.5

func site() -> Vector2:
	return ROUTE[0]

func build() -> void:
	_thief = Passerby.new(&"aldeano", {&"cara": &"kofi"}, 2)
	put(_thief, ground(ROUTE[0]))
	sign_over(_thief, "Ladrón")
	for i in range(1, ROUTE.size() - 1, 2): # obstáculos cruzados: él los rodea, vos saltás o das la vuelta
		var dir := (ROUTE[i + 1] - ROUTE[i - 1]).normalized()
		var across := Vector2(-dir.y, dir.x)
		for k in [-1, 1]:
			_prop("cerca" if i % 4 == 1 else "caja", ground(ROUTE[i] + across * 2.4 * k), atan2(-dir.x, -dir.y))

func _prop(kind: String, at: Vector3, yaw: float) -> Node3D:
	var n := Node3D.new()
	n.add_child(Props.model(kind, Vector3(0.9, 0.9, 0.9), Color("5a4028")))
	n.add_child(Props.solid(Vector3(1.6, 0.8, 0.5) if kind == "cerca" else Vector3(0.8, 0.8, 0.8)))
	put(n, at)
	n.rotation.y = yaw
	return n

func tick(delta: float, p: Player) -> void:
	target = _thief.global_position
	var gap := p.global_position.distance_to(target)
	if not _going:
		objective = "Buscá al ladrón"
		if gap < 14.0:
			_going = true
			var path := PackedVector3Array()
			for i in ROUTE.size() - 1: # puntos cada 3 m para que siga el relieve
				var steps := ceili(ROUTE[i].distance_to(ROUTE[i + 1]) / 3.0)
				for s in range(1, steps + 1):
					path.append(ground(ROUTE[i].lerp(ROUTE[i + 1], float(s) / steps)))
			_thief.go(path)
			say("Ladrón", "¡No me vas a agarrar, gil!")
		return
	_time += delta
	_thief.pace = pace(_time, gap)
	_drop_in -= delta
	if _drop_in <= 0.0 and _time < TIRED and gap < 20.0:
		_drop_in = 7.0
		var back := _thief.global_position + (p.global_position - _thief.global_position).normalized() * 1.8
		_junk.append(_prop("barril", floor_at(back), randf() * TAU))
		AudioService.play(&"romper_urna", back)
		if _junk.size() > 4:
			_junk.pop_front().queue_free()
	objective = ("¡Atrapalo!" if _time < TIRED else "Se está cansando. ¡Ahora!") + " · a %d m" % roundi(gap)
	bar = clampf(1.0 - _time / TIRED, 0.05, 1.0) # su aliento
	_far = _far + delta if gap > LOST else 0.0
	if gap < 1.9 and _time >= 4.0:
		say("Ladrón", "Está bien, está bien. Tomá la bolsa.")
		Jobs.complete(100 if _time < TIRED else 0)
	elif _far > 4.0:
		Jobs.fail("Lo perdiste de vista")
	elif _thief.arrived():
		Jobs.fail("Llegó a su escondite")

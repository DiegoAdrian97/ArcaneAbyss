extends Mission
## H03 y J06. Oleadas distintas en composición y rumbo, algo que cuidar (o un reloj, o sin curas) y un líder al final.

## [rumbo en grados (0 = norte), enemigos, élites]
const DEFENSE: Array = [
	[0, ["bandolero", "bandolero", "bandolera"], 0],
	[90, ["fiera_monte", "fiera_monte", "fiera_monte"], 0],
	[210, ["bandolero", "bandolera", "bruto_camino", "bandolera"], 1],
	[300, ["esbirro_oseo", "esbirro_oseo", "esbirro_oseo", "hechicero", "esbirro_oseo"], 1],
	[140, ["bruto_camino", "bandolero", "bandolera"], 1],
]
const PLANS := {
	2: DEFENSE,
	9: [[0, ["bruto_camino", "guardia_orden", "bandolera"], 2], [120, ["acechador", "acechador", "hechicero"], 2],
		[240, ["guardian", "esbirro_oseo", "esbirro_oseo"], 2], [60, ["guardia_orden", "guardia_orden", "invocador"], 2]],
	10: [[45, ["bandolero", "bandolera", "bandolero"], 1], [170, ["espectro", "espectro", "esbirro_oseo"], 1],
		[280, ["guardia_orden", "hechicero", "bandolera"], 1], [0, ["guardian", "acechador"], 1]],
	11: [[0, ["bruto_camino", "toro_ceniza"], 2], [180, ["guardian", "guardia_orden"], 2]],
}
const REST := 10.0
const CLOCK := 150.0

var _wait := 6.0
var _running := false
var _cart: Node3D
var _tag: Label3D
var _cap := 0.0

static func leader(job: int) -> String:
	return "Rulo Dosfilos, jefe de la banda" if job == 2 else ""

func site() -> Vector2:
	return Vector2(-86, 176)

func _state() -> Dictionary:
	var d := Jobs.state()
	if not d.has(&"wave"):
		d[&"wave"] = 0
		d[&"hp"] = 100
		d[&"time"] = 0
	return d

func build() -> void:
	var d := _state()
	d[&"wave"] = int(d.get(&"cleared", 0)) # una oleada a medias se vuelve a pelear
	var at := ground(site())
	if Jobs.current() == 2:
		_cart = put(Props.model("carro", Vector3(2.0, 1.2, 3.0), Color("6a4a2a")), at)
		_tag = sign_over(_cart, "", 2.6)
	else:
		var stone := put(Props.model("menhir", Vector3(0.9, 2.4, 0.9), Color("5c5660")), at)
		sign_over(stone, String(Jobs.LIST[Jobs.current()].title).get_slice(" · ", 0), 3.0, Color("ff6a5a"))

func tick(delta: float, p: Player) -> void:
	var job := Jobs.current()
	var plan: Array = PLANS[job]
	var d := _state()
	var at := ground(site())
	target = at
	var near := p.global_position.distance_to(at) < 30.0
	if not _running and d[&"wave"] == 0 and not near:
		objective = "Andá al lugar de la defensa" if job == 2 else "Andá a la piedra del desafío"
		return
	_running = true
	var c := p.combatant
	if job == Jobs.NO_HEAL: # nada cura: la vida solo baja
		_cap = c.health if _cap <= 0.0 else minf(_cap, c.health)
		if c.health > _cap:
			c.health = _cap
			c.health_changed.emit(c.health, c.max_health())
	if job == 9:
		d[&"time"] = float(d[&"time"]) + delta
		if d[&"time"] >= CLOCK:
			Jobs.fail("Se acabó el tiempo")
			return
	var clock := " · %d s" % ceili(CLOCK - float(d[&"time"])) if job == 9 else ""
	var left := alive()
	if left == 0:
		d[&"cleared"] = d[&"wave"]
		if int(d[&"wave"]) >= plan.size():
			Jobs.complete(int(d[&"hp"]) if job == 2 else 0)
			return
		_wait -= delta
		objective = "Oleada %d de %d en %d s%s" % [int(d[&"wave"]) + 1, plan.size(), maxi(0, ceili(_wait)), clock]
		if _wait <= 0.0:
			_spawn(plan[int(d[&"wave"])], at, int(d[&"wave"]) == plan.size() - 1)
			d[&"wave"] = int(d[&"wave"]) + 1
			_wait = 3.0 if job == 9 else REST
	else:
		objective = "Oleada %d de %d · quedan %d%s" % [int(d[&"wave"]), plan.size(), left, clock]
		if job == 11 and left == 1 and int(d[&"wave"]) > 0:
			enemies[0].buff_damage = 1.35
			enemies[0].buff_speed = 1.25
	if job == 2:
		var close := press(at, 4.5)
		d[&"hp"] = maxf(0.0, float(d[&"hp"]) - close * delta * 1.2)
		bar = float(d[&"hp"]) / 100.0
		_tag.text = "Carro de grano · %d %%" % ceili(float(d[&"hp"]))
		if d[&"hp"] <= 0.0:
			Market.invasion()
			Jobs.fail("Rompieron el carro")

func _spawn(wave: Array, at: Vector3, last: bool) -> void:
	var dir := Vector3.FORWARD.rotated(Vector3.UP, -deg_to_rad(float(wave[0])))
	var side := dir.cross(Vector3.UP)
	var list: Array = wave[1]
	for i in list.size():
		foe(StringName(list[i]), at + dir * 16.0 + side * (i - list.size() / 2.0) * 2.2, i < int(wave[2]))
	if last and leader(Jobs.current()) != "":
		var boss := foe(&"bruto_camino", at + dir * 19.0, true, leader(Jobs.current()))
		if boss:
			boss.model.scale *= 1.25
			say(boss.display_name, "¡Ese grano es mío! ¡Arriba, inútiles!")
	var from := {0: "el norte", 45: "el noreste", 60: "el noreste", 90: "el este", 120: "el sudeste", 140: "el sudeste", 170: "el sur", 180: "el sur",
		210: "el sudoeste", 240: "el sudoeste", 280: "el oeste", 300: "el noroeste"}
	EventBus.toast.emit("Vienen desde %s" % from.get(int(wave[0]), "todos lados"), &"mal")

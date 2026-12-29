extends Mission
## H08. Una ciudad caída lejos de todo: dos calles, casas sin techo, plaza, un acertijo de piedras y el cofre.

const CENTER := Vector2(-306, 20)
const STONES: Array = [["la Luna", Vector2(-7, -6), Color("9fc4ff")], ["el Sol", Vector2(7, -6), Color("ffc24a")],
	["la Raíz", Vector2(-7, 6), Color("7bdd6a")], ["la Ceniza", Vector2(7, 6), Color("c8c2b8")]]
const ORDER: Array[int] = [3, 2, 0, 1]
const RIDDLE := "Primero hubo ceniza. De la ceniza, raíz. Sobre la raíz veló la luna, y recién entonces volvió el sol."

var _lights: Array[OmniLight3D] = []
var _progress := 0
var _chest: Chest

func site() -> Vector2:
	return CENTER

## Devuelve el nuevo avance; un error vuelve a cero.
static func press_stone(progress: int, stone: int) -> int:
	if progress >= ORDER.size():
		return progress
	return progress + 1 if ORDER[progress] == stone else 0

func _piece(path: String, at: Vector2, yaw: float, solid: Vector3 = Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	var art := Props.model("res://assets/models/" + path + ".glb", Vector3.ONE, Color("66606a"))
	for part: MeshInstance3D in art.find_children("*", "MeshInstance3D", true, false):
		part.visibility_range_end = 160.0
	n.add_child(art)
	if solid != Vector3.ZERO:
		n.add_child(Props.solid(solid))
	put(n, ground(CENTER + at))
	n.rotation.y = yaw
	return n

func build() -> void:
	for i in range(-10, 11): # calles en cruz
		for at: Vector2 in [Vector2(i * 2.2, 0), Vector2(0, i * 2.2)]:
			var slab := Props.box(Vector3(2.1, 0.12, 2.1), Color("565058"))
			put(slab, ground(CENTER + at))
	for block: Vector2 in [Vector2(-15, -13), Vector2(14, -14), Vector2(-14, 14), Vector2(15, 13), Vector2(-21, -5), Vector2(20, 5)]:
		var turn := 0.0 if block.x * block.y > 0.0 else PI / 2.0
		var side := Vector2(cos(turn), -sin(turn))
		var deep := Vector2(sin(turn), cos(turn))
		# tres lados en pie y el frente caído
		_piece("env/ruinas/muro_a", block - deep * 3.0, turn, Vector3(4.0, 2.4, 0.7))
		_piece("env/ruinas/muro_b", block - side * 3.0, turn + PI / 2.0, Vector3(3.6, 1.8, 0.7))
		_piece("env/ruinas/muro_b", block + side * 3.0, turn - PI / 2.0, Vector3(3.6, 1.8, 0.7))
		_piece("env/ruinas/columna_caida", block + deep * 3.6, turn + 0.3)
		_piece("nat/roca_b", block + side * 1.2, turn * 2.0)
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		_piece("env/ruinas/columna_a" if i % 3 else "env/ruinas/columna_b", Vector2(cos(a), sin(a)) * 10.5, a, Vector3(0.8, 3.0, 0.8))
	_piece("env/ruinas/arco", Vector2(24, 0), PI / 2.0)
	_piece("env/ruinas/arco", Vector2(-24, 0), PI / 2.0)
	_piece("env/ruinas/altar_antiguo", Vector2(0, -3.5), 0.0, Vector3(1.6, 1.0, 1.0))
	for i in STONES.size():
		var art := Props.model("res://assets/models/env/ruinas/menhir.glb", Vector3(0.8, 2.0, 0.8), Color("5c5660"))
		var s := spot(ground(CENTER + STONES[i][1]), "Tocar la piedra de " + String(STONES[i][0]), _touch.bind(i), art)
		s.add_child(Props.solid(Vector3(0.8, 2.0, 0.8)))
		sign_over(s, String(STONES[i][0]).to_upper(), 2.9, STONES[i][2])
		var light := Props.light(STONES[i][2], 2.5, 6.0, Vector3(0, 2.4, 0))
		light.visible = false
		s.add_child(light)
		_lights.append(light)
	var tablet := Inscription.new()
	tablet.uid = &"valle/ciudad_tablilla"
	tablet.title = "Tablilla de la plaza"
	tablet.text = RIDDLE
	put(tablet, ground(CENTER + Vector2(0, 4)))
	_chest = Chest.new()
	_chest.uid = &"valle/ciudad_cofre"
	_chest.tier = "jefe"
	_chest.level = GameSession.character.level
	_chest.hidden = not GameSession.world.flags.get(&"ciudad_abierta", false)
	put(_chest, ground(CENTER + Vector2(0, -6)))

func _touch(i: int) -> void:
	if GameSession.world.flags.get(&"ciudad_abierta", false):
		return
	_progress = press_stone(_progress, i)
	for k in _lights.size():
		_lights[k].visible = ORDER.find(k) < _progress
	if _progress == 0:
		AudioService.play(&"ui_error")
		say("Vos", "Las piedras se apagan. El orden era otro.")
	elif _progress == ORDER.size():
		GameSession.set_flag(&"ciudad_abierta", true)
		_chest.reveal()
		AudioService.play(&"puerta_piedra")
		say("Ciudad sepultada", "La plaza tiembla. Algo sube junto al altar.", 5.0)
	else:
		AudioService.play(&"runa_nueva")

func tick(_delta: float, p: Player) -> void:
	target = ground(CENTER)
	var open: bool = GameSession.world.flags.get(&"ciudad_abierta", false)
	objective = "Abrí el cofre de la plaza" if open else ("Buscá la ciudad al oeste" if p.global_position.distance_to(target) > 30.0 else "Resolvé las piedras de la plaza")
	if Jobs.current() == 7 and _chest.is_done():
		Jobs.complete()

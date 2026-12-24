extends RefCounted
## Base de las suites: aserciones, partida limpia y combatientes de prueba.

var tree: SceneTree
var failures: Array[String] = []
var asserts := 0
var _nodes: Array[Node] = []

func reset() -> void:
	failures.clear()
	asserts = 0
	GameSession.new_game(0, "Prueba", &"normal")
	CombatResolver.rng.seed = 1

func cleanup() -> void:
	for n in _nodes:
		if is_instance_valid(n):
			n.free()
	_nodes.clear()

func ok(cond: bool, msg: String) -> void:
	asserts += 1
	if not cond:
		failures.append(msg)

func eq(a: Variant, b: Variant, msg: String) -> void:
	ok(typeof(a) == typeof(b) and a == b or (a is float or b is float) and is_equal_approx(float(a), float(b)), "%s: %s != %s" % [msg, a, b])

## Actor Node3D con Combatant en pos. Sin crítico salvo que se pida.
func actor(faction: Combatant.Faction, hp: float = 100.0, pos: Vector3 = Vector3.ZERO, level: int = 1) -> Combatant:
	var body := Node3D.new()
	body.position = pos
	var s := StatBlock.new()
	s.set_base(&"vida_max", hp)
	s.set_base(&"mana_max", 100.0)
	s.set_base(&"resistencia_max", 100.0)
	var c := Combatant.new()
	c.setup(s, level, faction)
	body.add_child(c)
	tree.root.add_child(body)
	_nodes.append(body)
	return c

func advance(c: Combatant, seconds: float, step: float = 0.1) -> void:
	for i in roundi(seconds / step):
		CombatResolver.tick(c, step)

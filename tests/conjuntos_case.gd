extends "res://tests/test_case.gd"
## Ayudas de las pruebas de conjuntos.

const P := Combatant.Faction.PLAYER
const E := Combatant.Faction.ENEMY
const DT := 1.0 / 30.0

func _sets() -> Array:
	return Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return c.gear and not String(c.id).begins_with("orden_"))

func _wear(set_id: StringName, n: int, level := 15) -> void:
	var c := GameSession.character
	c.level = maxi(c.level, level)
	c.equipment.clear()
	var col := Database.get_def(&"collection", set_id) as CollectionDefinition
	for p: StringName in col.pieces.slice(0, n):
		var it := LootService.make_item(p, level, &"conjunto", LootService.seeded(3))
		it.affixes.clear()
		var slot := it.definition().slot
		c.equipment[&"anillo_1" if slot == &"anillo" else slot] = it
	GameSession.rebuild_stats()
	GameSession.stats.remove_source(StringName("tramo:" + set_id)) # acá se mide el efecto, no lo que suma el tramo

var _fx: Node3D

## Jugador con el lanzador de verdad y las estadísticas del personaje; las armas pegan por HitInfo.
func _me() -> Combatant:
	_fx = Node3D.new()
	tree.root.add_child(_fx)
	_nodes.append(_fx)
	SpellVfx.root_override = _fx
	var body := Node3D.new()
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(GameSession.stats, GameSession.character.level, P)
	body.add_child(c)
	var caster := SpellCaster.new()
	caster.combatant = c
	body.add_child(caster)
	_fx.add_child(body)
	return c

func _foe(at: Vector3, hp := 100000.0) -> Combatant:
	var f := actor(E, hp, at, 1)
	return f

func _fxs(c: Combatant) -> SetEffects:
	return c.get_parent().find_children("Conjuntos", "", true, false)[0] as SetEffects

func _hit(me: Combatant, foe: Combatant, amount := 100.0, tags: Array[StringName] = [&"arma", &"melee"], element: StringName = &"fisico") -> HitResult:
	me.clock += 0.3
	var h := HitInfo.make(me, amount, element, tags)
	h.can_crit = false
	return foe.receive(h)

func _wait(me: Combatant, seconds: float) -> void:
	for i in roundi(seconds / DT):
		me.clock += DT
		_fxs(me).step(DT)

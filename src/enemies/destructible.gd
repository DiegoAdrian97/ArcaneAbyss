class_name Destructible
extends StaticBody3D
## Objetivo rompible de jefes: braseros, placas de cristal, ecos.

signal destroyed(who: Destructible)

var combatant: EnemyCombatant
var boss_owner: Node
var visual_node: Node3D

static func create(parent: Node, pos: Vector3, hp: float, level: int, radius: float, height: float, visual: Node3D, solid: bool = true) -> Destructible:
	var d := Destructible.new()
	d.collision_layer = 1 if solid else 0
	d.collision_mask = 0
	d.position = pos
	d.add_to_group(&"enemies")
	var c := EnemyCombatant.new()
	c.name = "Combatant"
	c.owner_actor = d
	var st := StatBlock.new()
	st.set_base(&"vida_max", Formulas.enemy_hp(hp, level))
	c.setup(st, level, Combatant.Faction.ENEMY)
	d.combatant = c
	d.add_child(c)
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position.y = height * 0.5
	d.add_child(cs)
	var hurt := Area3D.new()
	hurt.collision_layer = 1 << 4
	hurt.collision_mask = 0
	hurt.monitoring = false
	hurt.set_meta(&"combatant", c)
	hurt.add_child(cs.duplicate())
	d.add_child(hurt)
	var centre := Marker3D.new()
	centre.name = "centro"
	centre.position.y = height * 0.6
	d.add_child(centre)
	d.add_child(visual)
	d.visual_node = visual
	c.died.connect(func(_h: HitInfo) -> void:
		EnemyFx.burst(d, d.combatant.aim_point(), Color(1.0, 0.6, 0.2), 40, 6.0)
		EnemyFx.sound(d, "impacto_piedra", d.global_position)
		Rotos.romper(d.visual_node)
		d.destroyed.emit(d)
		d.queue_free())
	parent.add_child(d)
	return d

func filter_hit(_hit: HitInfo) -> bool:
	return true

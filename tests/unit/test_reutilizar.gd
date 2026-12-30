extends "res://tests/test_case.gd"
## Reserva de flechas, áreas, marcas, emisores y luces: no crecen con el uso y salen como nuevos.

## Como un nivel: EnemyFx.root_of busca `effects`.
class Level extends Node3D:
	var effects: Node3D = self

var _holder: Node3D

func _setup() -> void:
	_holder = Level.new()
	tree.root.add_child(_holder)
	_nodes.append(_holder)
	SpellVfx.root_override = _holder

func _ctx() -> Node3D:
	var n := Node3D.new()
	_holder.add_child(n)
	return n

func _idle(key: StringName) -> int:
	return (_holder.get_meta(Pool.META, {}).get(key, []) as Array).size()

## 40 usos de a `peak` a la vez: cuenta instancias distintas.
func _cycle(peak: int, make: Callable, done: Callable) -> int:
	var seen := {}
	for i in 40 / peak:
		var live: Array = []
		for k in peak:
			var n: Node = make.call()
			seen[n.get_instance_id()] = true
			live.append(n)
		for n: Node in live:
			done.call(n)
	return seen.size()

func _empties(key: StringName, peak: int) -> void:
	eq(_idle(key), peak, "guardados %s" % key)
	var idle: Array = (_holder.get_meta(Pool.META)[key] as Array).duplicate()
	ok(idle.all(func(n: Node) -> bool: return not n.is_inside_tree()), "%s fuera del árbol" % key)
	Pool.clear(_holder)
	eq(_idle(key), 0, "vacío %s" % key)
	ok(idle.all(func(n: Variant) -> bool: return not is_instance_valid(n)), "%s liberados" % key)

func test_flecha() -> void:
	_setup()
	var make := func() -> Node:
		var a := ArrowProjectile.take(_holder)
		eq([a.damage, a.pierce, a.element, a.velocity, a.exclude.size(), a._age, a._stuck, a._paid, a._hit.size(), a.source], [10.0, 0, &"fisico", Vector3.ZERO, 0, 0.0, false, false, 0, null], "flecha nueva")
		a.damage = 30.0
		a.pierce = 2
		a.velocity = Vector3(3, 1, 0)
		a.position = Vector3(1, 2, 3)
		_holder.add_child(a)
		a._stuck = true
		return a
	var done := func(a: ArrowProjectile) -> void:
		a._age = ArrowProjectile.LIFE
		a._physics_process(0.1)
	eq(_cycle(4, make, done), 4, "flechas creadas")
	_empties(&"flecha", 4)

func test_area() -> void:
	_setup()
	var ctx := _ctx()
	var make := func() -> Node:
		var h := Hazard.spawn(ctx, null, Vector3(1, 0, 0), {"delay": 0.0, "linger": 1.0, "radius": 4.0, "pull": 2.0})
		eq([h.damage, h.tick, h.knockback, h._t, h._next, h._armed, h.statuses.size()], [8.0, 0.6, 0.0, 0.0, 0.0, false, 0], "área nueva")
		ok(h.is_in_group(&"enemy_hazards") and h.visible and h.position == Vector3(1, 0, 0), "en juego")
		return h
	var done := func(h: Hazard) -> void:
		h._physics_process(0.1)
		h._physics_process(2.0)
		ok(not h.is_in_group(&"enemy_hazards"), "fuera del grupo")
	eq(_cycle(3, make, done), 3, "áreas creadas")
	var h := Hazard.spawn(ctx, null, Vector3.ZERO, {"delay": 0.0})
	eq([h.linger, h.radius, h.pull, h._disc.visible], [0.0, 2.0, 0.0, false], "reciclada sin restos")
	h._physics_process(0.1)
	_empties(&"area", 3)

func test_marca() -> void:
	_setup()
	var ctx := _ctx()
	var make := func() -> Node:
		var t := Telegraph.spawn(ctx, &"circle", Vector3.ONE, Vector3.FORWARD, 2.0, 0.0, Color.RED, 0.2, true)
		eq(t.elapsed, 0.0, "marca nueva")
		eq((t.material_override as ShaderMaterial).get_shader_parameter(&"progress"), 0.0, "sin llenar")
		return t
	var done := func(t: Telegraph) -> void:
		t._physics_process(1.0)
	eq(_cycle(4, make, done), 4, "marcas creadas")
	var kept := Telegraph.spawn(ctx, &"circle", Vector3.ZERO, Vector3.FORWARD, 2.0, 0.0, Color.RED, 0.2)
	eq(_idle(&"marca"), 4, "la que alguien guarda no sale de la reserva")
	kept._physics_process(1.0)
	ok(kept.is_queued_for_deletion(), "y se libera")
	_empties(&"marca", 4)

func test_emisores_y_luces() -> void:
	_setup()
	var seen := {}
	for i in 40:
		var n := VfxNode.new(1.0)
		_holder.add_child(n)
		var g := VfxParticles.add(n, &"sparks", &"fuego", 1.0, 0.1, 1.0, true)
		eq([g.scale, g.visible, g.emitting, g.amount_ratio, g.get_parent()], [Vector3.ONE, true, true, 1.0, n], "emisor nuevo")
		var l := n.glow(Color.RED, 2.0, 3.0)
		ok(not l.light_negative and l.light_color == Color.RED and is_equal_approx(l.light_volumetric_fog_energy, 1.4), "luz nueva")
		seen[g.get_instance_id()] = true
		seen[l.get_instance_id()] = true
		g.scale = Vector3.ONE * 3.0
		g.visible = false
		g.amount_ratio = 0.5
		l.light_negative = true
		l.light_volumetric_fog_energy = 0.0
		if i % 2 == 0:
			n.free()
		else: # como en el juego
			n.queue_free()
			await tree.process_frame
	eq(seen.size(), 2, "un emisor y una luz para 40 efectos")
	eq(VfxLib._lights, 0, "cuenta de luces")
	eq(_idle(&"luz"), 1, "luz guardada")
	_empties(&"gpu", 1)

func test_limite_y_cambio_de_nivel() -> void:
	_setup()
	var before := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var level := Node3D.new()
	tree.root.add_child(level)
	for i in 10:
		var n := Node3D.new()
		level.add_child(n)
		Pool.give(level, &"x", n, 4)
	eq((level.get_meta(Pool.META)[&"x"] as Array).size(), 4, "límite")
	var idle: Array = (level.get_meta(Pool.META)[&"x"] as Array).duplicate()
	level.free()
	ok(idle.all(func(n: Variant) -> bool: return not is_instance_valid(n)), "al irse el nivel no queda nada")
	await tree.process_frame
	ok(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= before, "sin huérfanos")

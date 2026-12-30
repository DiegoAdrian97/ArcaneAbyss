extends "res://tests/test_case.gd"
## Las definitivas: cada clase dibuja todas las suyas sin error y sin nodos colgados.

const Look := preload("res://src/magic/ultimates/ultimate_look.gd")

func _correr(n: VfxNode, que: String) -> void:
	for k in 30:
		n.advance(0.05)
	var piezas := n.find_children("*", "MeshInstance3D", true, false)
	ok(not piezas.is_empty(), que + " dibuja")
	for mi: Node in piezas:
		var t := (mi as MeshInstance3D).transform
		ok(t.origin.is_finite() and t.basis.x.is_finite(), que + " sin NaN")

func test_cada_clase_tiene_las_suyas() -> void:
	VfxLib.manual = true
	var root := Node3D.new()
	tree.root.add_child(root)
	_nodes.append(root)
	SpellVfx.root_override = root
	for rol: String in Look.CLASES:
		var c := Color.RED
		_correr(Look.activar(rol, c, Vector3.ZERO), rol + " activar")
		_correr(Look.impacto(rol, c, Vector3.ZERO, 4.0), rol + " impacto")
		_correr(Look.descarga(rol, c, Vector3.ZERO), rol + " descarga")
		_correr(Look.onda(rol, c, Vector3.ZERO, 22.0), rol + " onda")
		for n: VfxNode in [Look.proyectil(rol, c), Look.techo(rol, c, 22.0), Look.forma(rol, c), Look.cortejo(rol, c)]:
			root.add_child(n)
			_correr(n, rol + " persistente")
	ok(not Look.tiene(""), "sin clase usa lo de siempre")
	SpellVfx.root_override = null
	VfxLib.manual = false

func test_cada_clase_corre_su_definitiva() -> void:
	for rol: String in Look.CLASES:
		var id: StringName = SpellCaster.ClassUlt.KIT[rol][0]
		var me := actor(Combatant.Faction.PLAYER, 500.0)
		me.hero_class = rol
		actor(Combatant.Faction.ENEMY, 100000.0, Vector3(0, 0, -3)) # la del Asesino pide un enemigo cerca
		var caster := SpellCaster.new()
		me.get_parent().add_child(caster)
		caster.combatant = me
		caster.free_mode = true
		me.stats.add_flag(&"t", &"def_meteoritos")
		var salio := caster.cast_ultimate(Vector3(0, 1.6, 0), Vector3(0, -0.3, -1).normalized(), id)
		ok(salio, "%s %s sale" % [rol, id])
		if salio:
			var u := caster.ultimate
			eq(u.role, rol, "%s %s sabe su clase" % [rol, id])
			for k in 200:
				if is_instance_valid(u) and not u.is_queued_for_deletion():
					u.step(0.1)
			ok(not is_instance_valid(u) or u.is_queued_for_deletion(), "%s %s termina" % [rol, id])
		cleanup()

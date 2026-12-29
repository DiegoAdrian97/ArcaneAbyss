extends "res://tests/test_case.gd"

func test_all_techniques() -> void:
	var c := GameSession.character
	var keys := {}
	for role: String in SpellFactory.Kit.DISCIPLINES:
		c.hero_class = role
		c.level = 100
		eq(String(SpellVfx.Art.SCORE[role]).split(" ").size(),30,role)
		for i in 30:
			var k := SpellFactory.Kit.key(role,i)
			var parts := k.split(".")
			var s := SpellFactory.build(parts[0],parts[1],parts[2],null,c)
			var p := SpellVfx.Art.profile(s)
			ok(not p.is_empty(),String(k))
			if p.is_empty():
				continue
			eq(s.tier,6,"maestría")
			var n := VfxNode.new()
			SpellVfx.Art.attach(n,s,"cast",0.45)
			n.advance(0.07)
			var art := n.get_child(0) as MeshInstance3D
			var initial := art.transform
			n.advance(0.08)
			ok(art.transform.is_finite() and not art.transform.is_equal_approx(initial),"movimiento "+String(k))
			ok(art.mesh.get_surface_count() == 1,"una superficie")
			keys[k] = true
			n.free()
	eq(keys.size(),180,"cobertura")


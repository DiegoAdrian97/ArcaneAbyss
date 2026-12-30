extends "res://tests/test_case.gd"
## En sigilo el jugador se ve como un fantasma y la pantalla se nubla apenas.

func _meshes(p: Player) -> Array[Node]:
	return p.viewmodel.find_children("*", "MeshInstance3D", true, false) + p.body.find_children("*", "MeshInstance3D", true, false)


func test_fantasma() -> void:
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	p.velo._process(0.1)
	ok(_meshes(p).size() > 10 and _meshes(p).all(func(m: MeshInstance3D) -> bool: return m.transparency == 0.0), "a la vista, opaco")
	p.combatant.procs[&"velo_ninja"] = p.combatant.clock + 4.0
	p.velo._process(1.0)
	eq(p.velo.cantidad, 1.0, "entra en sigilo")
	ok(_meshes(p).all(func(m: MeshInstance3D) -> bool: return is_equal_approx(m.transparency, VeloSigilo.TRANSPARENCIA)), "manos, armas, cara y cuerpo")
	var nueva := MeshInstance3D.new()
	p.viewmodel.add_child(nueva)
	p.velo._process(VeloSigilo.REPASO + 0.01)
	ok(nueva.transparency > 0.5, "un arma que saca en sigilo también")
	p.combatant.procs.erase(&"velo_ninja") # atacar lo rompe
	p.velo._process(1.0)
	ok(p.velo.cantidad == 0.0 and _meshes(p).all(func(m: MeshInstance3D) -> bool: return m.transparency == 0.0), "al romperse vuelve a verse")

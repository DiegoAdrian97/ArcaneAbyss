extends "res://tests/test_case.gd"
## Luz volumétrica: sol y luna en la niebla, rayos de sol en pantalla y halos de faroles.

func test_curvas() -> void:
	ok(Atmosphere.energia_en_niebla(0.1, 0.0) > Atmosphere.energia_en_niebla(0.8, 0.0), "sol bajo enciende más el aire")
	ok(Atmosphere.energia_en_niebla(0.8, 1.0) > Atmosphere.energia_en_niebla(0.8, 0.0), "el haz de la ventana se marca")
	ok(RayosSol.fuerza_sol(0.1, 0.0, 0.0) > RayosSol.fuerza_sol(0.9, 0.0, 0.0), "rayos más fuertes con sol bajo")
	eq(RayosSol.fuerza_sol(0.4, 1.0, 0.0), 0.0, "nublado sin rayos")
	eq(RayosSol.fuerza_sol(-0.1, 0.0, 0.0), 0.0, "sin sol no hay rayos")
	eq(RayosSol.fuerza_en(Vector2(0.5, 0.5), 0.5), 0.5, "sol en cuadro")
	eq(RayosSol.fuerza_en(Vector2(1.6, 0.5), 0.5), 0.0, "sol lejos del cuadro")


func test_calidades() -> void:
	var antes := 0
	for name: String in ["bajo", "medio", "alto", "ultra"]:
		var p: Dictionary = GfxQuality.PRESETS[name]
		ok(bool(p.rayos_sol) and int(p.rayos_num) >= 8, name + " con rayos de sol")
		eq(bool(p.volumetrica), name != "bajo", name + " niebla volumétrica")
		ok(int(p.vol_tam) >= antes, name + " no baja la resolución")
		antes = int(p.vol_tam)


func test_en_el_mundo() -> void:
	var cam := Camera3D.new()
	tree.root.add_child(cam)
	_nodes.append(cam)
	cam.make_current()
	var a := Atmosphere.new()
	a.avanzar_hora = false
	tree.root.add_child(a)
	_nodes.append(a)
	var farol := Props.light(Color.WHITE, 1.0, 5.0, Vector3.ZERO)
	var propio := Props.light(Color.WHITE, 1.0, 5.0, Vector3.ZERO)
	propio.light_volumetric_fog_energy = 7.0
	for l: Node in [farol, propio]:
		tree.root.add_child(l)
		_nodes.append(l)
	a.set_region(&"valle")
	a.set_weather(&"despejado", 0.0)
	GameSession.world.hour = 8.0
	var alba := Vector3(cos((8.0 - 6.0) / 12.0 * PI), sin((8.0 - 6.0) / 12.0 * PI) * a.region.sol_alto, 0.42).normalized()
	cam.look_at(alba * 10.0)
	a._halos = 0.0
	a._update(0.01)
	ok(a._rayos.visible, "mirando al sol se ven los rayos")
	ok(a.sun.light_volumetric_fog_energy > 1.0, "el sol enciende la niebla")
	eq(farol.light_volumetric_fog_energy, Atmosphere.HALO, "el farol tiene halo")
	eq(propio.light_volumetric_fog_energy, 7.0, "respeta el valor propio")
	cam.look_at(-alba * 10.0)
	a._update(0.01)
	ok(not a._rayos.visible, "de espaldas al sol no se dibujan")
	a.set_region(&"cripta")
	cam.look_at(alba * 10.0)
	a._update(0.01)
	ok(not a._rayos.visible, "bajo tierra no hay rayos")

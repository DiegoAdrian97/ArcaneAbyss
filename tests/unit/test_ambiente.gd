extends "res://tests/test_case.gd"

func test_estaciones_por_semana_y_cambio_progresivo() -> void:
	eq(Estacion.de(1), 0, "arranca en primavera")
	eq(Estacion.de(8), 1, "semana 2")
	eq(Estacion.de(22), 3, "invierno")
	eq(Estacion.de(29), 0, "vuelve a empezar")
	eq(Estacion.fase(1, 12.0), 0.0, "la primera semana entra entera")
	ok(Estacion.peso(Estacion.fase(8, 6.0), 0) > 0.5, "el verano entra de a poco")
	eq(Estacion.peso(Estacion.fase(12, 0.0), 1), 1.0, "verano pleno")
	ok(Estacion.fase(29, 12.0) > 3.0, "de invierno a primavera pasa por 3..4, no por el otoño")

func test_sonido_por_bioma_hora_y_clima() -> void:
	var day := Paisaje.capas(&"valle", 8.0, &"despejado", false, false, 0, 4, false, 0.5)
	ok(day.llamadas.has(&"paisaje_pajaro") and day.bucles.has(&"paisaje_hojas"), "de día: pájaros y copas")
	var night := Paisaje.capas(&"valle", 23.0, &"despejado", false, false, 0, 4, false, 0.5)
	ok(night.bucles.has(&"paisaje_grillos") and night.llamadas.has(&"paisaje_buho"), "de noche: grillos y búho")
	ok(not Paisaje.capas(&"valle", 8.0, &"lluvia", false, false, 0, 4, false, 0.5).llamadas.has(&"paisaje_pajaro"), "con lluvia no cantan")
	ok(Paisaje.capas(&"ciudad", 10.0, &"despejado", false, false, 0, 0, false, 0.5).llamadas.has(&"paisaje_martillo"), "ciudad")
	ok(Paisaje.capas(&"cripta", 10.0, &"despejado", false, true, 0, 0, false, 0.5).llamadas.has(&"paisaje_gota"), "cueva")
	for id: String in ["hojas", "grillos", "cigarras", "buho", "cuervo", "rana", "perro", "campana", "martillo", "gota"]:
		ok(ResourceLoader.exists("res://assets/audio/sfx/paisaje_%s.wav" % id), "audio " + id)

func test_bichos_huyen_y_salen_a_su_hora() -> void:
	var away := FaunaChica.flee(Vector2(3, 0), Vector2.ZERO, 8.0, 0.0)
	ok(away.x > 0.9, "escapa para el otro lado")
	eq(FaunaChica.flee(Vector2(30, 0), Vector2.ZERO, 8.0, 0.0), Vector2.ZERO, "lejos no se asusta")
	ok(FaunaChica.out_now(FaunaChica.Kind.MURCIELAGO, 23.0, &"despejado", 0), "murciélagos de noche")
	ok(not FaunaChica.out_now(FaunaChica.Kind.MURCIELAGO, 12.0, &"despejado", 0), "no de día")
	ok(not FaunaChica.out_now(FaunaChica.Kind.PATO, 12.0, &"despejado", 3), "sin patos en invierno")
	for kind: int in [0, 1, 2, 4]:
		ok(FaunaChica._mesh(kind).get_surface_count() == 1, "malla %d" % kind)

func test_objetos_flotantes_se_apoyan() -> void:
	var box := AABB(Vector3(0, 1.0, 0), Vector3(1, 1, 1))
	eq(Apoyo.correction(box, 1.0, 1.0), 0.0, "apoyado")
	eq(Apoyo.correction(box, 0.9, 0.9), 0.0, "10 cm se toleran")
	ok(Apoyo.correction(box, 0.5, 0.5) < -0.4, "flotando baja")
	ok(Apoyo.correction(box, 1.8, 1.8) > 0.7, "enterrado sube")
	eq(Apoyo.rest_on(box, [AABB(Vector3(0, 0, 0), Vector3(2, 1, 2))]), 1.0, "sobre un mostrador")
	eq(Apoyo.rest_on(box, [AABB(Vector3(0, 0, 0), Vector3(2, 3, 2))]), 1.0, "dentro de un estante queda")

## Recorre los lugares de las dos regiones armadas y deja cero flotando o enterrados.
func test_los_lugares_de_las_regiones() -> void:
	for id: String in ["valle", "ciudad"]:
		var region := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate() as Region
		tree.root.add_child(region)
		_nodes.append(region)
		# `settle` ya los corrigió al armar: no puede quedar ninguno.
		var after := Apoyo.review(region, false)
		ok((after.apoyos as PackedVector4Array).size() > 100, "%s: revisa los objetos (%d)" % [id, after.apoyos.size()])
		ok((after.mal as Array).is_empty(), "%s: quedan mal %d %s" % [id, after.mal.size(), str(after.mal.slice(0, 8))])
		var moved: Array = region.get_meta(&"corregidos", [])
		print("apoyo %s: %d objetos revisados, %d corregidos %s" % [id, after.apoyos.size(), moved.size(), str(moved.slice(0, 6))])
		region.free()

func test_rayos_de_sol_y_humo() -> void:
	eq(AmbienteFx.shaft_strength(0.3, 0.0, true), 0.0, "de noche o bajo tierra no")
	ok(AmbienteFx.shaft_strength(0.3, 0.0, false) > AmbienteFx.shaft_strength(0.95, 0.0, false), "sol bajo pega más")
	eq(AmbienteFx.shaft_strength(0.3, 1.0, false), 0.0, "nublado no")
	ok(AmbienteFx.smoke_gravity(Vector2(1, 0)).x > 0.5, "el humo se acuesta con el viento")
	ok(Estacion.aviso(15).begins_with("Otoño"), "se dice la estación")
	ok((load("res://data/region_ambiente/valle.tres") as RegionAmbience).ceniza_aire > 0.0, "ceniza en el valle")

func test_contacto_elige_lo_cercano() -> void:
	var points: Array[Vector4] = [Vector4(50, 0, 0, 1), Vector4(5, 0, 0, 1), Vector4(1, 0, 0, 1)]
	var near := SombraContacto.nearest(points, Vector3.ZERO, 28.0, 1)
	ok(near.size() == 1 and near[0].x == 1.0, "solo lo más cercano dentro del alcance")

func test_huellas() -> void:
	ok(Huellas.mark(&"nieve", 0.0, false, 0.0).a > 0.0 and Huellas.mark(&"tierra", 1.0, false, 0.0).a > 0.0, "nieve y barro marcan")
	eq(Huellas.mark(&"piedra", 1.0, true, 1.0).a, 0.0, "la piedra no")
	var h := Huellas.new()
	tree.root.add_child(h)
	_nodes.append(h)
	for i in Huellas.MAX + 40:
		h.stamp(Vector3(i, 0, 0), Vector3.UP, Vector3.FORWARD, Color(0, 0, 0, 0.5), i % 2 == 0, 0.3)
	eq(h.count(), Huellas.MAX, "tope fijo")
	h.trample(Vector3(3, 0, 3))
	ok(h.trail_at(Vector3(3, 0, 3)) > 0.9, "el pasto se aplasta")
	for i in 12:
		h.fade_trail(0.1)
	eq(h.trail_at(Vector3(3, 0, 3)), 0.0, "y se vuelve a parar")

extends "res://tests/test_case.gd"
## Descarte por cámara: cajas ajustadas y esqueletos en pausa fuera del cuadro.

func _camera() -> Camera3D:
	var cam := Camera3D.new()
	tree.root.add_child(cam)
	_nodes.append(cam)
	cam.make_current()
	return cam


func test_planos() -> void:
	var cam := _camera()
	var planos := cam.get_frustum()
	ok(Encuadre.toca(planos, Vector3(0, 0, -20), 1.0), "adelante se ve")
	ok(not Encuadre.toca(planos, Vector3(0, 0, 20), 8.0), "atrás no")
	ok(Encuadre.toca(planos, Vector3(0, 0, 5), 8.0), "pegado a la espalda cuenta: su sombra puede entrar")
	ok(not Encuadre.toca(planos, Vector3(60, 0, -10), 8.0), "al costado no")


func test_animar() -> void:
	var anim := AnimationPlayer.new()
	tree.root.add_child(anim)
	_nodes.append(anim)
	var lib := AnimationLibrary.new()
	var clip := Animation.new()
	clip.length = 10.0
	lib.add_animation(&"idle", clip)
	anim.add_animation_library(&"", lib)
	anim.play(&"idle")
	var left := 0.0
	for i in 60:
		left = Encuadre.animar(anim, false, left, 1.0 / 60.0)
	eq(anim.callback_mode_process, AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL, "fuera de cuadro no anima el motor")
	left = Encuadre.animar(anim, true, left, 1.0 / 60.0)
	eq(anim.callback_mode_process, AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE, "a la vista vuelve el motor")
	ok(absf(anim.current_animation_position - 1.0) < 0.05, "no pierde tiempo: %s" % anim.current_animation_position)


func test_cajas() -> void:
	var span := GrassField._span(PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 3.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21.0, 0, 0, 0, 0, 0, 0, 0, 0]))
	eq(span, Vector2(3.0, 21.0), "pasto en ladera")
	var h := Huellas.new()
	tree.root.add_child(h)
	_nodes.append(h)
	ok(not h._node.visible, "sin huellas no se dibuja")
	h.stamp(Vector3(500, 2, 300), Vector3.UP, Vector3.FORWARD, Color.BLACK, false, 0.3)
	h.stamp(Vector3(504, 2, 300), Vector3.UP, Vector3.FORWARD, Color.BLACK, false, 0.3)
	h.fit()
	ok(h._node.visible and h._node.custom_aabb.size.x < 8.0 and h._node.custom_aabb.has_point(Vector3(500, 2, 300)), "caja justa")
	h.clock += Huellas.LIFE + 1.0
	h.fit()
	ok(not h._node.visible, "borradas, se apaga")

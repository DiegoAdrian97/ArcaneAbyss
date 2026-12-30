extends "res://tests/test_case.gd"
## La pose sale de capturas elegidas por lo que hace el cuerpo: rápido, sin que patine el pie apoyado y al compás del paso.

const DT := 1.0 / 60.0

var _at := Vector3.ZERO
var _yaw := 0.0
var _phase := 0.0


func _walk(b: PlayerBody, speed: float, turn: float, seconds: float, each := Callable()) -> void:
	for i in roundi(seconds / DT):
		_yaw += turn * DT
		_at += Vector3(0, 0, -speed * DT).rotated(Vector3.UP, _yaw)
		_phase += speed * DT / (MotionMatch.cycle(speed) * 0.5)
		b.global_transform = Transform3D(Basis(Vector3.UP, _yaw), _at)
		b.walk(&"walk", speed, _phase, 0.0, turn, DT)
		b.advance(DT)
		if each.is_valid():
			each.call()


func _body() -> PlayerBody:
	var b := PlayerBody.new()
	tree.root.add_child(b)
	b.manual_animation()
	_at = Vector3.ZERO
	_yaw = 0.0
	_phase = 0.0
	return b


func test_elige_la_captura_segun_el_movimiento() -> void:
	ok(MotionMatch.ready(), "está el banco")
	var bank := MotionMatch.bank
	eq(bank.pose.size(), bank.frames * bank.bones.size(), "poses completas")
	eq(bank.features.size(), bank.frames * 6, "rasgos completos")
	var b := _body()
	for i in bank.bones.size():
		eq(b._skeleton.get_bone_name(i), bank.bones[i], "mismos huesos en el mismo orden")
	for want: Array in [[1.1, 0.0], [3.2, 0.0], [4.2, 0.0], [-1.0, 0.0], [3.2, 1.2], [3.2, -1.2]]:
		_walk(b, want[0], want[1], 1.2)
		var speed := 0.0
		var turn := 0.0
		var n := [0]
		var sum := [0.0, 0.0]
		_walk(b, want[0], want[1], 0.8, func() -> void:
			var m := bank.motion[int(b._matcher.index)]
			sum[0] -= m.y
			sum[1] += m.z
			n[0] += 1)
		speed = sum[0] / n[0]
		turn = sum[1] / n[0]
		ok(absf(speed - float(want[0])) < maxf(0.45, absf(want[0]) * 0.25), "a %.1f m/s, captura de %.1f" % [want[0], speed])
		ok(float(want[1]) == 0.0 or signf(turn) == signf(want[1]) and absf(turn) > 0.3, "girando %.1f, captura que gira %.1f" % [want[1], turn])
	b.free()


func test_el_pie_apoyado_no_patina() -> void:
	var b := _body()
	var last := {}
	var slips: Array[float] = []
	var jump := [0.0]
	var look := func() -> void:
		for i in 2:
			var at := b._skeleton.global_transform * b._skeleton.get_bone_global_pose(b._bone(["foot.l", "foot.r"][i])).origin
			if last.has(i):
				if b._held[i] != Vector3.INF and last[i][1]:
					slips.append((at - (last[i][0] as Vector3)).slide(Vector3.UP).length() / DT)
				jump[0] = maxf(jump[0], at.distance_to(last[i][0]))
			last[i] = [at, b._held[i] != Vector3.INF]
	for v: float in [1.1, 3.2, 5.0, 3.2, -1.0]:
		_walk(b, v, 0.0, 1.5, look)
	_walk(b, 3.2, 1.2, 1.5, look)
	slips.sort()
	ok(slips.size() > 200, "pisa (%d cuadros)" % slips.size())
	ok(slips[slips.size() * 9 / 10] < 0.25, "patina %.2f m/s" % slips[slips.size() * 9 / 10])
	ok(float(jump[0]) < 0.3, "ningún salto de pie entre cuadros (%.2f m)" % jump[0])
	b.free()


func test_vuelve_a_los_clips_y_es_barato() -> void:
	var b := _body()
	_walk(b, 3.2, 0.0, 0.5)
	ok(b._matching, "andando busca")
	var hip := b._bone("upperleg.l")
	var before := b._skeleton.get_bone_pose_rotation(hip)
	b.play(&"idle")
	b.advance(DT)
	ok(not b._matching, "quieto usa su clip")
	ok(before.angle_to(b._skeleton.get_bone_pose_rotation(hip)) < 0.15, "y no pega un salto")
	var t := Time.get_ticks_usec()
	for i in 40:
		b._matcher.aim(3.0 + i * 0.02, 0.2, i * 0.05, DT)
		b._matcher.search(i * 40)
	t = (Time.get_ticks_usec() - t) / 40
	print("    búsqueda: %d µs entre %d cuadros" % [t, MotionMatch.bank.candidates.size()])
	ok(t < 4000, "%d µs por búsqueda" % t)
	b.free()


func test_clips_propios_empalman() -> void:
	var a := PlayerBody.new()
	var walk := a._anim.get_animation(&"walk")
	var run := a._anim.get_animation(&"run")
	eq(ClipMatch.entry(walk, 0.3, walk), 0.0, "el mismo clip no empalma")
	var x := ClipMatch.entry(walk, 0.05, run) / run.length
	var y := ClipMatch.entry(walk, 0.05 + walk.length * 0.5, run) / run.length
	ok(absf(absf(wrapf(x - y, -0.5, 0.5)) - 0.5) < 0.18, "con el otro pie adelante entra medio ciclo después")
	eq(ClipMatch.gait(1.0, PackedFloat32Array([1.4, 4.0])), 0, "despacio camina aunque quiera correr")
	eq(ClipMatch.gait(3.6, PackedFloat32Array([1.4, 4.0])), 1, "ligero corre")
	a.free()

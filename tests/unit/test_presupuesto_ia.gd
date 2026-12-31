extends "res://tests/test_case.gd"
## El reparto de tiempo entre enemigos: el tope corta, nadie queda olvidado y el que pega nunca espera.


func test_tope_y_turnos() -> void:
	AiBudget._frame = -1
	var frame := 900000
	var waited: Array[float] = []
	waited.resize(60)
	waited.fill(0.0)
	var longest := 0.0
	var most := 0
	for f in 120:
		var turns := 0
		AiBudget._roll(frame + f)
		AiBudget.limit = AiBudget.MAX_US # el tope no puede depender de los cuadros de la máquina que prueba
		for i in waited.size():
			waited[i] += 1.0 / 60.0
			if AiBudget.grant(i == 0, waited[i], frame + f):
				longest = maxf(longest, waited[i])
				waited[i] = 0.0
				turns += 1
				AiBudget.spent += 120.0 # cada uno "tarda" 120 µs
			else:
				ok(i != 0, "el que ataca pasa siempre")
		most = maxi(most, turns)
	ok(most < 60, "no piensan los 60 en el mismo cuadro (%d)" % most)
	ok(longest <= 0.3, "ninguno espera de más (%.2f s)" % longest)
	ok(AiBudget.pressure > 0.5, "la presión sube")
	ok(AiBudget.stretch(0) == 1.0 and AiBudget.stretch(3) > 1.4, "solo se espacian los de lejos")
	for f in 200:
		AiBudget.grant(false, 0.0, frame + 1000 + f)
	ok(AiBudget.pressure < 0.05, "y baja cuando sobra")


func test_segun_cuadros() -> void:
	eq(AiBudget.limit_for(60.0), AiBudget.MAX_US, "a 60, todo")
	eq(AiBudget.limit_for(25.0), AiBudget.MIN_US, "a 25, el mínimo")
	ok(AiBudget.limit_for(45.0) > AiBudget.MIN_US and AiBudget.limit_for(45.0) < AiBudget.MAX_US, "a 45, en el medio")

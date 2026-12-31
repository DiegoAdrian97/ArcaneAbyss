extends RefCounted
## Reloj de arena. Cada campanada tiene una o varias agujas simultáneas.
## Las letras ubican las horas, + alarga la aguja, - deja el centro libre,
## * rompe el eje, ! cambia el pivote al extremo y . detiene el reloj.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(float(a.range)),to,0.83,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var eje := locked
	var frente := (locked-e.global_position).slide(Vector3.UP).normalized()
	if frente.is_zero_approx():
		frente = e.facing()
	var golpes := {}
	var demora := 0.0
	for pulso in String(a.esfera).split(" "):
		if pulso != ".":
			var centros: Array[Vector3] = []
			var extremo := eje
			if pulso.contains("*"):
				centros.append(eje)
			for letra in pulso:
				var hora := "ABCDEFGHIJKL".find(letra)
				if hora < 0:
					continue
				var dir := frente.rotated(Vector3.UP,hora*TAU/12)
				for paso in range(2 if pulso.contains("-") else 1,5 if pulso.contains("+") else 3):
					extremo = eje + dir*(paso*1.14-0.44)
					centros.append(extremo)
			var t := e.create_tween()
			t.tween_interval(demora)
			t.tween_callback(_avisar.bind(e,a,centros,eje))
			t.tween_interval(0.42)
			t.tween_callback(_cobrar.bind(e,a,centros,golpes))
			if pulso.contains("!"):
				eje = extremo
		demora += 0.27

static func _avisar(e: Enemy, a: Dictionary, centros: Array[Vector3], eje: Vector3) -> void:
	if e.is_dead():
		return
	EnemyFx.burst(e,eje+Vector3.UP*0.18,Color("ffe390"),6,1.2)
	for p in centros:
		Telegraph.spawn(e,&"circle",p,e.facing(),0.86,0,EnemyFx.color(a.element),0.42,true)

static func _cobrar(e: Enemy, a: Dictionary, centros: Array[Vector3], golpes: Dictionary) -> void:
	if e.is_dead():
		return
	for p in centros:
		EnemyFx.burst(e,p+Vector3.UP*0.25,EnemyFx.color(a.element),11,2.6)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		if int(golpes.get(c.uid,0)) >= 2:
			continue
		for p in centros:
			if p.distance_to(c.world_position()) <= 0.88:
				golpes[c.uid] = int(golpes.get(c.uid,0))+1
				EnemyAttacks.strike(e,a,c)
				break

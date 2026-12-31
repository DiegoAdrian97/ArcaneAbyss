extends RefCounted
## Controles de paso. Cada letra coloca una barrera respecto a la marcha.
## X cobra al cruzar, S al quedarse, E al entrar, F al salir, D al cruzar
## hacia el lado positivo, R al volver. Una barra separa turnos de control.
const EJES := {
	"a":[0,0], "b":[90,0], "c":[45,0], "d":[-45,0],
	"i":[90,-1.65], "j":[90,1.65], "n":[0,1.65], "s":[0,-1.65],
	"u":[45,1.4], "v":[-45,1.4], "p":[45,-1.4], "q":[-45,-1.4]
}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(float(a.range)),to,1,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var frente := (locked-e.global_position).slide(Vector3.UP).normalized()
	if frente.is_zero_approx():
		frente = e.facing()
	var hits := {}
	var t := e.create_tween()
	for turno in String(a.control).split("/"):
		t.tween_callback(_abrir.bind(e,a,locked,frente,turno,hits))
		t.tween_interval(0.68)

static func _abrir(e: Enemy, a: Dictionary, centro: Vector3, frente: Vector3, turno: String, hits: Dictionary) -> void:
	if e.is_dead():
		return
	var antes := {}
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		antes[c.uid] = c.world_position()
	for par in turno.split(" "):
		var datos: Array = EJES[par[1]]
		var normal := frente.rotated(Vector3.UP,deg_to_rad(float(datos[0])))
		var origen := centro+normal*float(datos[1])
		var lado := normal.cross(Vector3.UP)
		var extremo := lado*3.2
		var alto := origen+Vector3.UP*0.45
		var modo := par[0]
		var color := Color("ffbd48") if modo in ["S","E"] else Color("d787ff")
		EnemyAttacks.beam_visual(e,alto-extremo,alto+extremo,a.element,0.055)
		for i in range(-3,4):
			Telegraph.spawn(e,&"circle",origen+lado*i,normal,0.8,0,color,0.55,true)
		var t := e.create_tween()
		t.tween_interval(0.55)
		t.tween_callback(_sellar.bind(e,a,origen,normal,modo,antes,hits))

static func _sellar(e: Enemy, a: Dictionary, origen: Vector3, normal: Vector3, modo: String, antes: Dictionary, hits: Dictionary) -> void:
	if e.is_dead():
		return
	var lado := normal.cross(Vector3.UP)
	for i in range(-3,4):
		EnemyFx.burst(e,origen+lado*i,EnemyFx.color(a.element),6,2.5)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		if not antes.has(c.uid) or int(hits.get(c.uid,0)) >= 2:
			continue
		var inicio: Vector3 = antes[c.uid]-origen
		var fin := c.world_position()-origen
		var x := inicio.dot(normal)
		var y := fin.dot(normal)
		var dentro := absf(y) <= 0.8 and absf(fin.dot(lado)) <= 3.2 and absf(fin.y) < 2.4
		var estaba := absf(x) <= 0.8 and absf(inicio.dot(lado)) <= 3.2 and absf(inicio.y) < 2.4
		var cobra := false
		match modo:
			"S": cobra = estaba and dentro
			"E": cobra = not estaba and dentro
			"F": cobra = estaba and not dentro
			_:
				if (x <= 0 and y > 0 and modo != "R") or (x >= 0 and y < 0 and modo != "D"):
					var cruce := inicio.lerp(fin,x/(x-y))
					cobra = absf(cruce.dot(lado)) <= 3.2 and absf(cruce.y) < 2.4
		if cobra:
			hits[c.uid] = int(hits.get(c.uid,0))+1
			EnemyAttacks.strike(e,a,c)

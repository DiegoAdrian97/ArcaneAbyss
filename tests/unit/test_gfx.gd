extends "res://tests/test_case.gd"

## Sin tiempos de GPU (Metal) la resolución baja si no llega a 60, y no vuelve a subir cada dos segundos.
func test_blind_governor() -> void:
	var q: Node = (load("res://src/gfx/gfx_quality.gd") as GDScript).new()
	tree.root.add_child(q)
	_nodes.append(q)
	q.set_process(false)
	q.call(&"apply", "mac")
	q.set(&"_blind", true)
	var limit := 1000.0 / 60.0 * 1.06
	for i in 3:
		q.call(&"_judge", 22.0, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "baja hasta el mínimo")
	for i in 15:
		q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "espera antes de subir")
	q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.65, "prueba subir")
	q.call(&"_judge", 18.5, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "no aguantó: vuelve")
	for i in 31:
		q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "ahora espera el doble")
	q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.65, "y vuelve a probar")

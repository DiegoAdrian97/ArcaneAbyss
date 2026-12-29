extends RefCounted
## Caras, pelos o cubrecabezas, barbas y tinte de la ropa de las personas (nodos cara_a, toca_b, barba_a… y quita_ropa del
## mismo .glb). Sale al azar pero fijo por enemigo (uid). Los materiales teñidos se comparten: uno por modelo y tinte.

const TINTES: Array[Color] = [Color.WHITE, Color(0.62, 0.8, 1.15), Color(1.2, 0.74, 0.55)]
static var _tintados: Dictionary = {}

static func vestir(root: Node3D, uid: StringName) -> void:
	var grupos := {}
	for m: MeshInstance3D in root.find_children("*_?", "MeshInstance3D", true, false):
		var g := String(m.name).get_slice("_", 0)
		if g in ["cara", "toca", "barba"]:
			if not grupos.has(g):
				grupos[g] = []
			grupos[g].append(m)
	var ropa := root.find_child("quita_ropa", true, false) as MeshInstance3D
	if grupos.is_empty() and not ropa:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(uid) if uid != &"" else randi()
	for g: String in ["cara", "toca", "barba"]:
		if not grupos.has(g):
			continue
		var piezas: Array = grupos[g]
		piezas.sort_custom(func(a: Node, b: Node) -> bool: return String(a.name) < String(b.name))
		var elegida := rng.randi_range(0, piezas.size() - (0 if g == "barba" else 1)) # barba: la última es "sin barba"
		for i in piezas.size():
			(piezas[i] as MeshInstance3D).visible = i == elegida
	var t := rng.randi_range(0, TINTES.size() - 1)
	if not ropa or t == 0:
		return
	for i in ropa.mesh.get_surface_count():
		var base := ropa.get_active_material(i) as BaseMaterial3D
		var key := "%s/%d" % [base.get_instance_id(), t]
		if not _tintados.has(key):
			var m := base.duplicate() as BaseMaterial3D
			m.albedo_color = TINTES[t]
			_tintados[key] = m
		ropa.set_surface_override_material(i, _tintados[key])

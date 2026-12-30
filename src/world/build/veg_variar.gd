class_name VegVariar
extends RefCounted
## Reparte especies nuevas sobre la dispersión ya hecha: cada mancha de bosque tiene su mezcla y cada región, sus rocas.
## No mueve ni agrega nada: mismo lugar, giro y tamaño, así el terreno, los caminos y la navegación siguen valiendo.

const ZONE := 92.0 ## metros de cada mancha
## región -> especie de origen -> una opción por mancha (la misma columna para todas: una mancha es una mezcla).
const WOODS := {
	"valle": {
		"arbol_bosque_a": ["arbol_bosque_a", "arbol_haya", "arbol_abedul", "arbol_alamo", "arbol_bosque_a", "arbol_haya"],
		"arbol_bosque_b": ["arbol_bosque_b", "pino_tejo", "arbol_abedul", "arbol_fresno", "pino_alerce", "arbol_bosque_b"],
		"arbol_bosque_c": ["arbol_bosque_c", "arbol_fresno", "arbol_haya", "arbol_fresno", "arbol_abedul", "arbol_alamo"],
		"pino_a": ["pino_a", "pino_a", "pino_alerce", "pino_alerce", "pino_a", "pino_tejo"],
		"pino_b": ["pino_b", "pino_tejo", "pino_b", "pino_tejo", "pino_b", "pino_b"],
		"arbol_otono": ["arbol_otono", "arbol_arce", "arbol_otono", "arbol_arce", "arbol_otono", "arbol_otono"],
		"arbol_dorado": ["arbol_dorado", "arbol_abedul", "arbol_dorado", "pino_alerce", "arbol_dorado", "arbol_dorado"],
		"roca_a": ["roca_a", "roca_h", "roca_g", "roca_a", "roca_h", "roca_g"],
		"roca_d": ["roca_d", "roca_h", "roca_d", "roca_g", "roca_d", "roca_h"],
		"acantilado": ["acantilado", "acantilado_b", "acantilado", "acantilado_b", "acantilado_b", "acantilado"],
	},
	"ciudad": {
		"arbol_bosque_a": ["arbol_arce", "arbol_bosque_a", "arbol_fresno", "arbol_haya", "arbol_alamo", "arbol_bosque_a"],
		"arbol_bosque_b": ["pino_tejo", "arbol_bosque_b", "pino_alerce", "arbol_haya", "arbol_bosque_b", "pino_tejo"],
		"arbol_bosque_c": ["arbol_haya", "arbol_bosque_c", "arbol_abedul", "arbol_bosque_c", "arbol_arce", "arbol_fresno"],
		"pino_a": ["pino_a", "pino_alerce", "pino_a", "pino_tejo", "pino_a", "pino_alerce"],
		"pino_b": ["pino_b", "pino_b", "pino_tejo", "pino_tejo", "pino_b", "pino_b"],
		"arbol_otono": ["arbol_arce", "arbol_otono", "arbol_otono", "arbol_arce", "arbol_otono", "arbol_arce"],
		"arbol_dorado": ["arbol_dorado", "arbol_dorado", "pino_alerce", "arbol_dorado", "arbol_abedul", "arbol_dorado"],
		"roca_a": ["roca_g", "roca_a", "roca_h", "roca_g", "roca_a", "roca_h"],
		"roca_d": ["roca_g", "roca_d", "roca_h", "roca_d", "roca_d", "roca_h"],
		"acantilado": ["acantilado_b", "acantilado", "acantilado_b", "acantilado", "acantilado", "acantilado_b"],
	},
	"marjal": {
		"arbol_pantano_a": ["arbol_pantano_a", "arbol_mangle", "arbol_pantano_a", "arbol_mangle", "pino_cipres", "arbol_pantano_a"],
		"arbol_pantano_b": ["arbol_pantano_b", "arbol_mangle", "pino_cipres", "arbol_pantano_b", "pino_cipres", "arbol_mangle"],
		"sauce": ["sauce", "arbol_mangle", "sauce", "pino_cipres", "sauce", "pino_cipres"],
		"roca_a": ["roca_musgo_a"], "roca_c": ["roca_musgo_b"], "roca_d": ["roca_musgo_b"], "roca_b": ["roca_musgo_c"], "roca_f": ["roca_musgo_c"],
		"acantilado": ["acantilado_b", "acantilado", "acantilado_b", "acantilado", "acantilado", "acantilado_b"],
	},
	"cordillera": {
		"pino_a": ["pino_nevado_a", "pino_cedro", "pino_a", "pino_torcido", "pino_nevado_a", "pino_cedro"],
		"pino_b": ["pino_nevado_b", "pino_nevado_b", "pino_b", "pino_torcido", "pino_torcido", "pino_nevado_b"],
		"roca_a": ["roca_helada_a"], "roca_c": ["roca_helada_c"], "roca_d": ["roca_helada_a", "roca_helada_c"], "roca_b": ["roca_helada_b"], "roca_f": ["roca_helada_b"],
		"acantilado": ["acantilado_helado", "acantilado_helado", "acantilado_b"],
	},
}
## Mide distinto que el original: factor de tamaño para ocupar parecido.
const FIT := {"acantilado_b": 0.86, "acantilado_helado": 0.95, "pino_cipres": 0.9}
## [especie, uno de cada tantos árboles de bosque]: retoños y algún gigante suelto.
const GUESTS := [["arbol_joven", 13], ["arbol_roble_viejo", 47]]
const BROADLEAF := ["arbol_haya", "arbol_fresno", "arbol_bosque_a", "arbol_bosque_c", "arbol_arce", "arbol_abedul"]


static func apply(d: VegData, region: String) -> void:
	if d.variada:
		return
	d.variada = true
	var table: Dictionary = WOODS.get(region, {})
	var noise := FastNoiseLite.new()
	noise.seed = hash(region)
	noise.frequency = 0.021
	var out := {}
	for species: String in d.instances:
		var list: PackedFloat32Array = d.instances[species]
		for i in range(0, list.size(), 5):
			var row := list.slice(i, i + 5)
			var to := pick(table, region, species, row, noise)
			row[4] *= float(FIT.get(to, 1.0)) if to != species else 1.0
			if not out.has(to):
				out[to] = PackedFloat32Array()
			out[to].append_array(row)
	d.instances = out


static func pick(table: Dictionary, region: String, species: String, row: PackedFloat32Array, noise: FastNoiseLite) -> String:
	var dice := hash([region, roundi(row[0] * 10.0), roundi(row[2] * 10.0)])
	if species.begins_with("arbol_muerto") and region != "abismo":
		return "arbol_muerto_c" if dice % 4 == 0 else species
	if not table.has(species):
		return species
	# Bordes torcidos: que la mancha no se lea como una cuadrícula.
	var at := Vector2(row[0], row[2]) + Vector2(noise.get_noise_2d(row[0], row[2]), noise.get_noise_2d(row[2] + 300.0, row[0])) * 46.0
	var options: Array = table[species]
	var to: String = options[posmod(hash([region, floori(at.x / ZONE), floori(at.y / ZONE)]), 6) % options.size()]
	if to in BROADLEAF and region in ["valle", "ciudad"]:
		for g: Array in GUESTS:
			if dice % int(g[1]) == 0:
				return g[0]
	return to

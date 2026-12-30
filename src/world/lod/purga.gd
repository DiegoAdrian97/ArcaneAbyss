extends RefCounted
## Al soltar una región, sus mallas seguían vivas en las cachés que comparten todas (lotes, atlas, copias lejanas, carteles
## de árboles). Se va lo que ya no usa nadie más que la caché; lo que todavía se ve no se toca.

const Atlas := preload("res://src/world/lod/atlas.gd")
const Batcher := preload("res://src/world/build/batcher.gd")
const Hlod := preload("res://src/world/lod/hlod.gd")


## Después de que se libere lo que está en cola.
static func later() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for i in 3:
		await tree.process_frame
	run()


## Se vacían las cachés y vuelve solo lo que otro mantiene vivo. Devuelve cuántas entradas se fueron.
static func run() -> int:
	var before := Hlod._simple.size() + Batcher._baked.size() + Batcher._ready_made.size() + Atlas._made.size() + TreeImpostor._done.size()
	var simple := _weak(Hlod._simple, func(k: Array, _v: Variant) -> Array: return [k[0]])
	var baked := _weak(Batcher._baked, func(k: Array, v: Mesh) -> Array: return [k[0], v])
	var united := _weak(Batcher._ready_made, func(k: Array, v: Variant) -> Array: return [k[0], v] if v else [k[0]])
	var made := _weak(Atlas._made, func(k: Mesh, v: Mesh) -> Array: return [k, v])
	var cards := _weak(TreeImpostor._done, func(_k: String, v: Variant) -> Array: return [v] if v else [])
	for e: Array in simple:
		if _alive(e):
			Hlod._simple[[e[0][0].get_ref(), e[1]]] = e[2]
	for e: Array in baked:
		if _alive(e):
			Batcher._baked[[e[0][0].get_ref()] + e[1]] = e[0][1].get_ref()
	for e: Array in united:
		if _alive(e):
			Batcher._ready_made[[e[0][0].get_ref()] + e[1]] = e[0][1].get_ref() if e[0].size() > 1 else null
	for e: Array in made:
		if _alive(e):
			Atlas._made[e[0][0].get_ref()] = e[0][1].get_ref()
	for e: Array in cards:
		if _alive(e):
			TreeImpostor._done[e[1]] = e[0][0].get_ref() if not e[0].is_empty() else null
	return before - Hlod._simple.size() - Batcher._baked.size() - Batcher._ready_made.size() - Atlas._made.size() - TreeImpostor._done.size()


## [[referencias débiles], resto de la clave, datos sueltos] y deja la caché vacía.
static func _weak(cache: Dictionary, meshes: Callable) -> Array:
	var out: Array = []
	for key: Variant in cache:
		var value: Variant = cache[key]
		var refs: Array = (meshes.call(key, value) as Array).map(func(m: Variant) -> WeakRef: return weakref(m))
		var rest: Variant = null
		if key is Array:
			rest = key[1] if cache == Hlod._simple else (key as Array).slice(1)
		elif key is String:
			rest = key
		out.append([refs, rest, value if value is Array else null])
	cache.clear()
	return out


static func _alive(e: Array) -> bool:
	return (e[0] as Array).all(func(r: WeakRef) -> bool: return r.get_ref() != null)

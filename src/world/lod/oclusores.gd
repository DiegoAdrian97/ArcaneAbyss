class_name Oclusores
extends RefCounted
## Tapas invisibles de casas, torres, murallas, islas y paredes (occlusion culling): lo que queda detrás no se dibuja.
## Las formas vienen de tools/arte/oclusores.py, que comprueba con rayos que nunca tapen algo que se ve.

const TABLA := "res://data/oclusores.json"
const NOMBRE := "Oclusor"

static var _formas: Dictionary = {} ## modelo -> [[PackedVector3Array, PackedInt32Array]...]
static var _leida := false


## Formas de un modelo ("res://assets/models/env/aldea/casa_a.glb"); vacío si no tapa.
static func formas(ruta: String) -> Array:
	if not _leida:
		_leida = true
		var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLA))
		for modelo: String in (datos if datos is Dictionary else {}):
			var lista: Array = []
			for f: Dictionary in datos[modelo]:
				var plano: Array = f.v
				var verts := PackedVector3Array()
				for i in range(0, plano.size(), 3):
					verts.append(Vector3(plano[i], plano[i + 1], plano[i + 2]))
				lista.append([verts, PackedInt32Array(f.i)])
			_formas["res://assets/models/%s.glb" % modelo] = lista
	return _formas.get(ruta, [])


## Junta las tapas de todos los modelos de `raiz` en un solo oclusor hijo suyo. Llamar antes de Batcher. Devuelve
## cuántos modelos tapan. Un lugar que ya trae tapas a mano (la Ciudad) queda como está.
static func vestir(raiz: Node3D) -> int:
	if raiz.has_node(NOMBRE) or not raiz.find_children("Tapa*", "OccluderInstance3D", true, false).is_empty():
		return 0
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	var n := _juntar(raiz, Transform3D.IDENTITY, verts, indices, true)
	poner(raiz, verts, indices)
	return n


static func sumar(ruta: String, xf: Transform3D, verts: PackedVector3Array, indices: PackedInt32Array) -> bool:
	var lista := formas(ruta)
	for f: Array in lista:
		var base := verts.size()
		verts.append_array(xf * (f[0] as PackedVector3Array))
		for i: int in f[1]:
			indices.append(base + i)
	return not lista.is_empty()


static func poner(padre: Node3D, verts: PackedVector3Array, indices: PackedInt32Array) -> OccluderInstance3D:
	if indices.is_empty():
		return null
	var forma := ArrayOccluder3D.new()
	forma.set_arrays(verts, indices)
	var o := OccluderInstance3D.new()
	o.name = NOMBRE
	o.occluder = forma
	padre.add_child(o)
	return o


static func _juntar(nodo: Node, xf: Transform3D, verts: PackedVector3Array, indices: PackedInt32Array, raiz := false) -> int:
	var n3 := nodo as Node3D
	if n3 != null and not raiz:
		if not n3.visible or n3.top_level:
			return 0
		xf = xf * n3.transform
	if n3 != null and n3.scene_file_path.ends_with(".glb"):
		return int(sumar(n3.scene_file_path, xf, verts, indices))
	var n := 0
	for c in nodo.get_children():
		n += _juntar(c, xf, verts, indices)
	return n

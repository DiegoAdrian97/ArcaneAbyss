class_name Piezas
## Mallas hechas en Blender (tools/arte/{efectos,jefes_piezas,roturas}.py), cargadas una vez y compartidas.

const EFECTOS := "res://assets/models/vfx/efectos.glb"
const JEFES := "res://assets/models/bosses/piezas.glb"
const ROTOS := "res://assets/models/rotos/rotos.glb"

static var _libros := {}

## nombre del nodo -> [malla, posición]
static func libro(ruta: String) -> Dictionary:
	if not _libros.has(ruta):
		var out := {}
		var raiz := (load(ruta) as PackedScene).instantiate()
		for n: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
			out[StringName(n.name)] = [n.mesh, n.position]
		raiz.free()
		_libros[ruta] = out
	return _libros[ruta]

static func malla(ruta: String, nombre: StringName) -> Mesh:
	return libro(ruta)[nombre][0]

static func efecto(nombre: StringName) -> Mesh:
	return malla(EFECTOS, nombre)

## Instancia de una pieza de jefe: cada superficie toma el material por su nombre; el resto, el del mundo.
static func nodo(nombre: StringName, materiales: Dictionary = {}, ruta: String = JEFES) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malla(ruta, nombre)
	vestir(mi, materiales)
	return mi

static func vestir(mi: MeshInstance3D, materiales: Dictionary) -> void:
	for i in mi.mesh.get_surface_count():
		var nombre := MaterialLibrary._surface_name(mi.mesh, i)
		var m: Material = materiales.get(nombre)
		if m == null:
			m = MaterialLibrary.get_material(nombre)
		if m:
			_poner(mi, i, m)

## Con una sola superficie va como material de la instancia: el override por superficie da error al liberarse.
static func _poner(mi: MeshInstance3D, i: int, m: Material) -> void:
	if mi.mesh.get_surface_count() == 1:
		mi.material_override = m
	else:
		mi.set_surface_override_material(i, m)

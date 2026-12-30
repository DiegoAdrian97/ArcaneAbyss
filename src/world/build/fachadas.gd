class_name Fachadas
extends RefCounted
## Dos casas del mismo modelo no se ven iguales: cornisas, fajas, balcones, toldos, estandartes y chimeneas según el
## lugar de cada una. Los adornos salen de tools/arte/adornos.py y comparten una sola textura (la trim sheet «molduras»).

const DIR := "res://assets/models/env/adornos/adorno_%s_%d.glb"
const MODELOS: Array[String] = ["edificio_a", "edificio_b", "edificio_c", "edificio_d", "edificio_e", "tienda_a", "tienda_b", "tienda_c",
	"casa_a", "casa_b", "casa_c", "taberna"]
const VARIANTES := 4
const LEJOS := 130.0 ## más allá lo dibuja Hlod, sin adornos

static var _mallas: Dictionary[String, Mesh] = {}


## Devuelve cuántos edificios vistió.
static func vestir(region: Node3D) -> int:
	var n := 0
	for casa: Node3D in region.find_children("*", "Node3D", true, false):
		var modelo := de_que_modelo(casa)
		if modelo == "" or casa.has_node(^"Adorno") or not casa.is_visible_in_tree():
			continue
		adornar(casa, modelo, variante(casa))
		n += 1
	return n


static func adornar(casa: Node3D, modelo: String, v: int) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Adorno"
	mi.mesh = malla(modelo, v)
	mi.visibility_range_end = LEJOS
	casa.add_child(mi)


## "" si no es un edificio de los que se visten.
static func de_que_modelo(n: Node3D) -> String:
	if n is MeshInstance3D and String(n.name).begins_with("Pareada"):
		return "edificio_d" # Region.split_lots: dos fachadas angostas
	var file := n.scene_file_path.get_file().get_basename()
	if file in MODELOS and not n.get_children().any(func(c: Node) -> bool: return String(c.name).begins_with("Pareada")):
		return file
	return ""


static func variante(casa: Node3D) -> int:
	var at := casa.global_position
	return posmod(hash([roundi(at.x * 2.0), roundi(at.z * 2.0)]), VARIANTES)


static func malla(modelo: String, v: int) -> Mesh:
	var file := DIR % [modelo, v]
	if not _mallas.has(file):
		var scene := (load(file) as PackedScene).instantiate()
		var found := scene as MeshInstance3D if scene is MeshInstance3D else scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		MaterialLibrary.apply_mesh(found.mesh)
		_mallas[file] = found.mesh
		scene.free()
	return _mallas[file]

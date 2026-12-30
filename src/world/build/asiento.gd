extends RefCounted
## Lo que una región a mano necesita al armarse y sale siempre igual: qué objetos se corren para quedar apoyados, dónde
## va la sombra de contacto y qué adorno lleva cada casa. Medirlo en plena partida frenaba el juego medio segundo;
## lo escribe tools/mundo/fundir.gd y lo cuida test_asiento.

const FILE := "res://assets/regions/fusion/%s_asiento.res"


static func bake(region: Region) -> void:
	var feet := PackedVector4Array()
	var at := region.global_position
	for p: Vector4 in region.get_meta(&"apoyados"):
		feet.append(p - Vector4(at.x, at.y, at.z, 0.0))
	var houses: Array = []
	for mi: Node in region.find_children("Adorno", "MeshInstance3D", true, false):
		var house := mi.get_parent() as Node3D
		houses.append([String(region.get_path_to(house)), Fachadas.de_que_modelo(house), Fachadas.variante(house)])
	var data := FusionData.new()
	data.celdas = [{"corregidos": region.get_meta(&"corregidos"), "apoyos": feet, "casas": houses}] as Array[Dictionary]
	ResourceSaver.save(data, FILE % region.region_id, ResourceSaver.FLAG_COMPRESS)


## Falso si no está horneado o la escena cambió: entonces se mide todo de nuevo.
static func put(region: Region) -> bool:
	var file := FILE % region.region_id
	if not ResourceLoader.exists(file):
		return false
	var data := (load(file) as FusionData).celdas[0]
	var moves: Array = data.corregidos
	var houses: Array = data.casas
	var pieces: Array[Node3D] = []
	for e: Array in moves + houses:
		pieces.append(region.get_node_or_null(NodePath(e[0])) as Node3D)
		if pieces[-1] == null:
			return false
	for i in moves.size():
		pieces[i].global_position += Vector3.UP * float(moves[i][1])
	for i in houses.size():
		Fachadas.adornar(pieces[moves.size() + i], houses[i][1], houses[i][2])
	var feet := PackedVector4Array()
	var at := region.global_position
	for p: Vector4 in data.apoyos:
		feet.append(p + Vector4(at.x, at.y, at.z, 0.0))
	region.set_meta(&"apoyados", feet)
	region.set_meta(&"corregidos", moves)
	return true
